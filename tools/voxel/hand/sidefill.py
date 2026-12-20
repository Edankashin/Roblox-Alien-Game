"""Side and back faces no board view verified take their neighbours' colour, not the front projection.
Cause (2026-12-19 streak review): hullpaint gives a face its own colour only where a view sees it first (g.face > 0). About a third of the
exposed side (+-x) and back (+y) faces are seen by no view (stair steps, flanks, the slabs deepen.py adds) and fall back to the CUBE's colour,
which hullpaint painted from the front cell of that (column, row) and spread unchanged through the whole depth (paint by normal, then the
"nearest painted cube" sweeps). Seen from the side, a front cell repeated along y is a horizontal streak.
Fix: each such face takes the median colour of its nearest VERIFIED faces of the same direction (a side face from side faces), snapped to
the palette. Verified faces, fine patches and front faces are not touched. export.py calls fill(g, fine) after deepen.apply."""
import json, os
import numpy as np
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
K_NEAR = 7
MIN_SHARE = 0.1  # a direction with fewer verified faces than this share of its unverified ones has too little to copy from (Radish back: 54 against 3155, all crown) and keeps its cube colour
BLEED = 90  # summed RGB over the face colour that counts as background bleed
TREAD = 1.0  # a tread takes its riser's colour as it is (0.85 drew dark lines from behind: the sun lights front and side treads, not back ones)


def fill(g, fine, dirs=(0, 1, 3, 4, 5), k=K_NEAR):
    """Returns the number of faces repainted per direction. g.face is changed in place; faces that get a colour lose any fine patch."""
    if g.face is None:
        return {}
    pal = np.array(g.rgb, float)
    pal = pal * (255 if pal.max() <= 1.0 else 1)
    solid = g.v > 0
    done = {}
    for d in dirs:
        ax, sg = d // 2, (1 if d % 2 else -1)
        ex = solid & ~np.roll(solid, -sg, axis=ax)
        if sg > 0:
            sl = [slice(None)] * 3; sl[ax] = slice(-1, None); ex[tuple(sl)] = solid[tuple(sl)]
        else:
            sl = [slice(None)] * 3; sl[ax] = slice(0, 1); ex[tuple(sl)] = solid[tuple(sl)]
        ver = ex & (g.face[d] > 0)
        todo = ex & (g.face[d] == 0)
        if ver.sum() < 20 or not todo.any() or ver.sum() < MIN_SHARE * todo.sum():
            continue
        w = np.array([1.0, 1.0, 1.0]); w[ax] = 0.35  # the plane of the face counts, the layers it sits in count little
        vp, tp = np.argwhere(ver), np.argwhere(todo)
        cols = pal[g.face[d][ver] - 1]
        pv, pt = g.part[tuple(vp.T)] * 1000.0, g.part[tuple(tp.T)] * 1000.0  # a foot takes a foot's colour, never the body's (parts in separate planes)
        _, nn = cKDTree(np.column_stack([vp * w, pv])).query(np.column_stack([tp * w, pt]), k=min(k, len(vp)))
        med = np.median(cols[nn], axis=1)
        idx = ((med[:, None, :] - pal[None]) ** 2).sum(-1).argmin(-1) + 1
        g.face[d][tuple(tp.T)] = idx
        for p in tp:
            fine.pop((d,) + tuple(int(x) for x in p), None)
        done[d] = len(tp)
    # rim bleed: a fine patch on a side or back face that holds texels far lighter than the face's own colour is the white background of the
    # thumbnail bleeding in at a silhouette step; those texels take the face colour (it drew a one-texel white line across the flank).
    for key in list(fine):
        d = key[0]
        if d in (0, 1, 3) and g.face[(d,) + key[1:]] > 0:
            px = np.array(fine[key], float); fc = pal[g.face[(d,) + key[1:]] - 1]
            hot = px.sum(-1) > fc.sum() + BLEED
            if hot.any():
                px[hot] = fc; fine[key] = px.astype(np.uint8)
    # treads: an up face (a step of the stair-stepped flank) showed the median of nearby faces of all four sides, front cells included, and
    # lit by the sun it drew a bright line across the side view. It now takes the median of its own cube's four side faces and the shade
    # of the cube below, so a tread matches its riser.
    ex = solid & ~np.roll(solid, -1, axis=2); ex[:, :, -1] = solid[:, :, -1]
    sides = np.stack([g.face[q] for q in range(4)])  # (4, nx, ny, nz)
    have = (sides > 0)
    cols = pal[np.maximum(sides, 1) - 1]  # (4, nx, ny, nz, 3)
    cnt = have.sum(0)
    ok = ex & (cnt >= 1)
    if ok.any():
        sel = np.argwhere(ok)
        cc = cols[:, sel[:, 0], sel[:, 1], sel[:, 2]]; hh = have[:, sel[:, 0], sel[:, 1], sel[:, 2]]
        cc = np.where(hh[..., None], cc, np.nan)
        med = np.nanmedian(cc, axis=0) * TREAD
        idx = ((med[:, None, :] - pal[None]) ** 2).sum(-1).argmin(-1) + 1
        g.face[5][tuple(sel.T)] = idx
        for p in sel:
            fine.pop((5,) + tuple(int(x) for x in p), None)
        done[5] = len(sel)
    return done


def enabled(alien, env=None):
    """SIDEFILL=1 forces it for every alien, SIDEFILL=0 for none; unset, the aliens listed in sidefill.json ("adopted") get it."""
    v = (os.environ if env is None else env).get("SIDEFILL")
    if v in ("1", "0"):
        return v == "1"
    with open(os.path.join(HERE, "sidefill.json")) as f:
        return alien in json.load(f).get("adopted", [])
