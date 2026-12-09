"""How well each built model fills the board's own side and front outlines.
python3 -I tools/voxel/hand/silcheck.py [Alien ...]
Also writes media/models-v3/<Alien>/silcheck.png: front then right view, upright as the board draws them; grey = filled as
the board, RED = board cells the model leaves EMPTY (what to fill), blue = model outside the board's outline (added parts).
Projects <alien>/grid.npz along the depth and width axes and compares each silhouette with the board figure's cell mask
(the same cells hullpaint reads). Prints, per view: iou (overlap / union), miss (share of the board's cells the model leaves
empty) and extra (share of the model's silhouette outside the board's). A low iou or a high miss in the right view means the
recipe's volumes do not fill the side profile (a neck, head or tail that is thin or absent)."""
import sys, os, importlib
import numpy as np

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
import score


def best(model, board):
    """best overlap of two boolean images over small shifts; both (cols, rows)"""
    h = max(model.shape[0], board.shape[0]) + 16; w = max(model.shape[1], board.shape[1]) + 16
    B = np.zeros((h, w), bool); B[8:8 + board.shape[0], 8:8 + board.shape[1]] = board
    top = (0, 0, 0, None)
    for dx in range(0, h - model.shape[0] + 1):
        for dz in range(0, w - model.shape[1] + 1):
            Mm = np.zeros((h, w), bool); Mm[dx:dx + model.shape[0], dz:dz + model.shape[1]] = model
            inter = (Mm & B).sum(); iou = inter / max(1, (Mm | B).sum())
            if iou > top[0]:
                top = (iou, 1 - inter / max(1, B.sum()), 1 - inter / max(1, Mm.sum()), (Mm.copy(), B.copy()))
    return top


def crop(m):
    xs = np.where(m.any(1))[0]; zs = np.where(m.any(0))[0]
    return m[xs[0]:xs[-1] + 1, zs[0]:zs[-1] + 1]


def main():
    from PIL import Image
    names = sys.argv[1:] or sorted(d for d in os.listdir(here) if os.path.exists(os.path.join(here, d, "grid.npz")))
    ms = score._measure()
    for low in names:
        low = low.lower()
        rec = importlib.import_module(f"{low}.recipe")
        alien = getattr(rec, "ALIEN", low.capitalize()); n = rec.BLOCKS_TALL
        g = np.load(os.path.join(here, low, "grid.npz"), allow_pickle=True)
        solid = g["v"] > 0  # 0 is empty
        out = [f"{alien:12s}"]; pics = []
        for view, axis in (("front", 1), ("right", 0)):
            occ, _ = ms["cells"](alien, view, n)
            board = crop(np.asarray(occ, bool)); model = crop(solid.any(axis))
            # the model is turned to the board's orientation (found, not assumed), so the picture is upright as the board draws it
            cands = [(best(m, board), k) for k, m in enumerate(t2 for t in (model, model.T) for t2 in (t, t[::-1], t[:, ::-1], t[::-1, ::-1]))]
            (iou, miss, extra, (Mm, B)), _ = max(cands, key=lambda c: c[0][0])
            img = np.full(Mm.shape + (3,), 245, np.uint8); img[Mm & B] = (150, 150, 150); img[B & ~Mm] = (230, 40, 40); img[Mm & ~B] = (60, 110, 230)
            pics.append(Image.fromarray(img).resize((img.shape[1] * 8, img.shape[0] * 8), Image.NEAREST))
            out.append(f"{view} iou {iou:.2f} miss {miss:.2f} extra {extra:.2f}")
        W = Image.new("RGB", (sum(p.width for p in pics) + 20, max(p.height for p in pics)), (255, 255, 255)); x = 0
        for p in pics:
            W.paste(p, (x, 0)); x += p.width + 20
        dst = os.path.join(here, "..", "..", "..", "media", "models-v3", alien, "silcheck.png")
        if os.path.isdir(os.path.dirname(dst)):
            W.save(dst)
        print("  ".join(out))


main()
