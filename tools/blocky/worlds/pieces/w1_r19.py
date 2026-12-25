"""Verdant habitat pieces and warm stone, Round 19A (the owner's "aliens appear randomly placed in fields" and "one grey wall"): a Moop burrow,
a fox den, tall dandelions, a bee skep, a hollow log, a tunnel mouth, a lookout rail, trail signs, a cairn, a bramble, a honey bloom and a
wind flag, each a silhouette that reads at avatar scale (a 5 stud avatar stands beside every one), built in the helpers of shape.py. Only
World 1's R19 ground (worlds/world1_r19.json) places them. The stone kinds are the warm moss tones that replace the periwinkle wall
(VerdantRock tile 131,130,197 x tint x about 0.76,0.81,1.04 under the day light: D2C262 gives about 84,83,73, AFCE4E about 71,82,50)."""
from shape import arc, blade, box, turn

SOIL, SOIL2, TURF, TURF2, CLOVER = "8A5A3B", "A8764F", "6FA82C", "86B82C", "B4D448"
STONE, STONE2, STONE3 = "B7A58A", "9A8A72", "7E705C"
DARK, MOSS, MOSS2, BARK, BARK2 = "2A1B14", "4E7A3A", "6FA82C", "6A4530", "543522"
HONEY, HONEY2, CREAM, PLUM, MINT, GOLD = "E8B53A", "D69A22", "F6EBCB", "6B3A63", "5FD8B0", "FFC93C"

_CL = {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantRock", "material": "Grass", "spawn": True}
KINDS = {
    "mossStone": dict(_CL, color="6FA82C", sideColor="7A8A3A", bodyColor="D2C262"),
    "vineStone": dict(_CL, color="5E9A34", sideColor="5E7A30", bodyColor="AFCE4E"),
    "rootStone": dict(_CL, color="7FB82C", sideColor="8A8A3A", bodyColor="E0B050"),
    "denRock": {"top": "VerdantRock", "side": "VerdantRock", "body": "VerdantRock", "color": "D8C85B", "sideColor": "C8B850", "bodyColor": "D2C262",
                "material": "Slate", "spawn": True},
}


def tuft(x, z, y=0.0, c=(CLOVER, TURF2)):
    return [box([0.5, 0.7, 0.5], [x, y + 0.35, z], c[0]), box([0.4, 0.5, 0.4], [x + 0.3, y + 0.25, z + 0.2], c[1])]


def moop_burrow():
    """A turf mound with a round dark doorway, a spray of loose soil in front, clover and a ring of pebbles."""
    out = [box([5.6, 1.3, 5.0], [0, 0.65, 0], SOIL), box([4.6, 1.2, 4.2], [0, 1.85, -0.1], TURF), box([3.2, 0.9, 3.0], [0, 2.9, -0.2], TURF2),
           box([1.6, 0.5, 1.4], [0, 3.55, -0.2], CLOVER)]
    out += [box([1.9, 1.5, 0.5], [0, 0.85, 2.45], DARK), box([2.4, 0.5, 0.7], [0, 1.85, 2.3], SOIL2), box([0.5, 1.4, 0.7], [-1.15, 0.8, 2.35], SOIL2),
            box([0.5, 1.4, 0.7], [1.15, 0.8, 2.35], SOIL2)]
    out += [box([3.0, 0.35, 1.6], [0, 0.18, 3.5], SOIL2), box([1.8, 0.3, 0.9], [-0.4, 0.45, 3.4], SOIL)]
    out += tuft(-2.2, 1.6)
    return out


def fox_den():
    """Two boulders and a lintel rock round a dark mouth, roots over the top, a scrap of orange fur at the lip."""
    out = [box([3.6, 3.4, 3.4], [-3.0, 1.7, 0], STONE), box([3.0, 2.2, 2.8], [-3.4, 4.3, 0.2], STONE2), box([3.4, 3.8, 3.2], [3.1, 1.9, 0.1], STONE2),
           box([2.6, 1.8, 2.6], [3.4, 4.6, 0], STONE), box([5.6, 1.6, 3.0], [0, 4.4, 0.4], STONE3), box([4.6, 0.9, 2.6], [0, 5.5, 0.4], MOSS2)]
    out += [box([2.8, 2.9, 1.8], [0, 1.45, 0.6], DARK), box([3.2, 0.5, 1.0], [0, 0.25, 2.2], SOIL2), box([1.8, 0.3, 1.0], [0.4, 0.55, 2.4], SOIL)]
    out += [box([0.35, 1.8, 0.35], [-1.6, 3.4, 1.9], BARK), box([0.35, 1.6, 0.35], [1.4, 3.5, 1.9], BARK)]
    out += [box([0.7, 0.4, 0.5], [1.2, 0.6, 2.6], "E2823C")]
    return out


def dandelion(puff=True):
    """A tall dandelion: a leaf rosette, a long stem and a seed puff of cream cubes round a pale core (the other, a golden bloom)."""
    out = [box([0.4, 5.2, 0.4], [0, 2.6, 0], "5E9A34"), box([0.3, 3.0, 0.3], [0.5, 1.6, 0.1], "6FA82C", roll=-14)]
    for k, yaw in enumerate((0, 180)):
        out += blade(yaw + 20, (0, 0.3, 0), [(1.3, 0.8, 18), (1.1, 0.7, -10)], [("5E9A34", "86B82C")[k % 2]], 0.2)
    if puff:
        out += [box([1.1, 1.1, 1.1], [0, 5.9, 0], "EDE3B0")]
        for k, (x, y, z) in enumerate(((0.9, 5.9, 0), (-0.9, 5.9, 0), (0, 5.9, 0.9), (0, 5.9, -0.9), (0, 6.8, 0))):
            out.append(box([0.7, 0.7, 0.7], [x, y, z], CREAM if k % 2 else "FFFFFF", yaw=(k * 37) % 90))
    else:
        out += [box([1.0, 0.8, 1.0], [0, 5.6, 0], "D98F1E"), box([2.6, 0.5, 0.7], [0, 5.9, 0], GOLD), box([0.7, 0.5, 2.6], [0, 5.9, 0], GOLD),
                box([2.0, 0.45, 0.6], [0, 6.1, 0], "FFE07A", yaw=45), box([2.0, 0.45, 0.6], [0, 6.1, 0], "FFE07A", yaw=-45)]
    return out


def bee_hive():
    """A straw skep on a stand: five bands of honey gold narrowing to a knob, a dark door, a flower box and a few bees (gold cubes)."""
    out = [box([0.5, 1.4, 0.5], [-1.4, 0.7, -1.4], BARK), box([0.5, 1.4, 0.5], [1.4, 0.7, -1.4], BARK), box([0.5, 1.4, 0.5], [-1.4, 0.7, 1.4], BARK),
           box([0.5, 1.4, 0.5], [1.4, 0.7, 1.4], BARK), box([3.6, 0.4, 3.6], [0, 1.6, 0], BARK2)]
    for k, (w, h) in enumerate(((3.2, 0.9), (3.5, 0.9), (3.2, 0.9), (2.5, 0.8), (1.6, 0.7))):
        y = 2.0 + sum(hh for _, hh in ((3.2, 0.9), (3.5, 0.9), (3.2, 0.9), (2.5, 0.8))[:k]) + h / 2
        out.append(box([w, h, w], [0, y, 0], (HONEY, HONEY2)[k % 2]))
    out += [box([0.5, 0.5, 0.5], [0, 5.35, 0], BARK), box([0.9, 0.8, 0.4], [0, 2.5, 1.7], DARK), box([1.5, 0.25, 0.8], [0, 2.05, 2.1], BARK2)]
    out += [box([0.35, 0.3, 0.3], [-1.0, 3.6, 2.4], GOLD, neon=False)]
    out += [box([3.0, 0.7, 1.0], [0, 0.35, 3.0], BARK2), box([0.6, 0.6, 0.6], [-1.0, 0.95, 3.0], "F06AB8"), box([0.6, 0.6, 0.6], [1.0, 0.95, 3.0], GOLD)]
    return out


def hollow_log():
    """A fallen trunk lying along X, octagonal, with a dark hollow at each end, pale cut rings, moss on top and a mushroom."""
    out = [box([7.0, 2.0, 3.0], [0, 1.5, 0], BARK), box([7.0, 3.0, 2.0], [0, 1.5, 0], BARK2), box([7.0, 2.4, 2.4], [0, 1.5, 0], BARK, yaw=0)]
    out += [box([0.3, 2.0, 2.0], [3.55, 1.5, 0], "C9A06A"), box([0.35, 1.3, 1.3], [3.62, 1.5, 0], DARK), box([0.3, 2.0, 2.0], [-3.55, 1.5, 0], "C9A06A"),
            box([0.35, 1.3, 1.3], [-3.62, 1.5, 0], DARK)]
    out += [box([4.0, 0.4, 1.8], [0.6, 3.05, 0], MOSS2), box([2.0, 0.3, 1.0], [-1.6, 3.2, 0.2], MOSS)]
    out += [box([0.3, 0.6, 0.3], [-0.6, 3.5, 0.4], CREAM), box([0.8, 0.3, 0.8], [-0.6, 3.9, 0.4], "F06AB8")]
    return out


def tunnel_mouth():
    """A stone arch over a doorway 6 studs wide and 6 high into a hill: stepped arch blocks, a mossy brow, hanging vines, roots and a lantern."""
    out = [box([2.2, 7.0, 3.2], [-4.2, 3.5, 0], STONE), box([2.2, 7.0, 3.2], [4.2, 3.5, 0], STONE2), box([2.6, 2.0, 3.6], [-4.0, 7.6, 0], STONE3), box([2.6, 2.0, 3.6], [4.0, 7.6, 0], STONE),
           box([5.2, 1.6, 3.6], [0, 7.2, 0], STONE2), box([8.4, 1.4, 3.4], [0, 8.6, 0], STONE), box([9.6, 0.9, 4.0], [0, 9.6, 0.2], MOSS2)]
    out += [box([1.6, 0.7, 1.4], [-4.9, 0.35, 2.0], STONE2), box([1.2, 0.5, 1.2], [5.0, 0.25, 2.2], STONE3)]
    out += [box([0.4, 3.2, 0.4], [-2.8, 6.1, 1.8], MOSS), box([0.4, 2.2, 0.4], [-1.4, 6.6, 1.8], MOSS2), box([0.4, 3.6, 0.4], [1.2, 5.9, 1.8], MOSS), box([0.4, 2.6, 0.4], [3.0, 6.4, 1.8], MOSS2)]
    out += [box([0.35, 1.6, 0.35], [-5.4, 9.2, 1.0], BARK), box([0.35, 1.9, 0.35], [5.6, 9.1, 1.0], BARK2)]
    out += [box([0.3, 0.9, 0.3], [4.0, 5.2, 1.9], BARK2), box([0.8, 0.8, 0.8], [4.0, 4.5, 1.9], GOLD, neon=True)]
    out += tuft(-6.0, 1.4, 0, (MOSS2, MOSS)) + tuft(6.2, 1.2, 0, (CLOVER, MOSS2))
    return out


def lookout_rail():
    """Rail round the edge of a lookout deck (an 8 stud square standing on y = 0, the open side at +Z): corner posts, two rails, a lantern pole, a plum pennant."""
    out = []
    for x in (-4, 4):
        for z in (-4, 4):
            out.append(box([0.5, 3.0, 0.5], [x, 1.5, z], BARK2))
    for z in (-4.0,):
        out += [box([8.5, 0.35, 0.35], [0, 2.7, z], BARK), box([8.5, 0.35, 0.35], [0, 1.6, z], BARK)]
    for x in (-4.0, 4.0):
        out += [box([0.35, 0.35, 8.5], [x, 2.7, 0], BARK), box([0.35, 0.35, 8.5], [x, 1.6, 0], BARK)]
    out += [box([0.4, 6.0, 0.4], [3.4, 3.0, -3.4], BARK2), box([1.2, 1.0, 1.2], [3.4, 6.2, -3.4], GOLD, neon=True), box([0.3, 3.4, 0.3], [-3.4, 3.7, -3.4], BARK),
            box([2.2, 1.2, 0.2], [-2.3, 6.5, -3.4], PLUM), box([1.4, 0.8, 0.2], [-1.5, 6.5, -3.4], CREAM)]
    return out


def trail_sign(color=MINT, loop=False):
    """A signpost: a plank post, a cream arrow board with a coloured tip pointing along +X and a small lower board; the loop sign carries a golden ring."""
    out = [box([0.55, 4.6, 0.55], [0, 2.3, 0], BARK2), box([0.8, 0.4, 0.8], [0, 4.7, 0], BARK),
           box([3.0, 0.95, 0.3], [1.5, 3.9, 0.35], CREAM), box([0.9, 0.95, 0.32], [3.3, 3.9, 0.35], color), box([0.5, 0.55, 0.32], [3.85, 3.9, 0.35], color),
           box([2.4, 0.8, 0.3], [-1.1, 2.9, -0.35], CREAM), box([0.8, 0.8, 0.32], [-2.5, 2.9, -0.35], PLUM)]
    if loop:
        out += arc(1.1, (0, 5.9, 0), 0, 360, 10, [0.7, 0.35, 0.35], [GOLD, "D98F1E"])
    return out


def split_tree():
    """A lightning-split dead tree: a pale bark trunk, split into two charred forks from a glowing crack, bare broken limbs and a few shards on the ground."""
    out = [box([3.4, 6.0, 3.4], [0, 3.0, 0], BARK), box([3.0, 5.0, 3.0], [0, 8.5, 0], BARK2), box([0.5, 9.0, 0.6], [0.0, 6.0, 1.7], "FFE9A0", neon=True),
           box([0.4, 5.0, 0.5], [0.3, 8.8, 1.55], "9FF0FF", neon=True)]
    out += [box([1.8, 7.0, 2.4], [-1.3, 14.0, 0], DARK, roll=8), box([1.6, 6.0, 2.2], [1.5, 13.0, 0], DARK, roll=-12), box([1.4, 3.0, 1.8], [-2.4, 18.2, 0], DARK, roll=14)]
    out += [box([4.0, 0.9, 0.9], [-3.6, 11.0, 0.3], BARK2, roll=24), box([3.0, 0.8, 0.8], [3.4, 9.5, -0.2], BARK2, roll=-20)]
    out += [box([2.6, 0.5, 0.7], [2.4, 0.25, 2.8], BARK, yaw=30), box([1.6, 0.4, 0.5], [-2.6, 0.2, 2.4], BARK2, yaw=-40)]
    return out


def cairn():
    """Stacked flat stones getting smaller, a golden pebble on top: the marker of a high place."""
    sizes = ((3.4, 0.9), (2.8, 0.8), (2.2, 0.7), (1.6, 0.6), (1.1, 0.5))
    out, y = [], 0.0
    for k, (w, h) in enumerate(sizes):
        out.append(box([w, h, w * 0.85], [0.12 * (k % 2), y + h / 2, 0], (STONE, STONE2, STONE3)[k % 3], yaw=k * 23))
        y += h
    out.append(box([0.5, 0.5, 0.5], [0, y + 0.25, 0], GOLD))
    return out


def bramble():
    """A tangle of dark thorny stems on a low mound, red berries, a few pale thorns: a den thicket's cover."""
    out = [box([4.4, 1.2, 4.0], [0, 0.6, 0], "3A5A26"), box([3.6, 1.4, 3.2], [0.2, 1.7, 0], "55792C"), box([2.4, 1.0, 2.2], [-0.3, 2.7, 0.1], "3A5A26")]
    out += [box([0.3, 2.8, 0.3], [-1.6, 1.8, 1.4], BARK2, roll=18), box([0.3, 2.4, 0.3], [1.6, 1.7, -1.2], BARK2, roll=-22), box([0.3, 3.0, 0.3], [0.2, 2.0, 1.6], BARK, roll=8)]
    out += [box([0.45, 0.45, 0.45], [-1.2, 2.3, 1.8], "C8344A"), box([0.45, 0.45, 0.45], [1.0, 2.8, 1.4], "C8344A"), box([0.4, 0.4, 0.4], [-0.2, 3.4, 0.6], "C8344A"),
            box([0.4, 0.4, 0.4], [1.8, 1.8, -0.9], "E0556A")]
    return out


def honey_bloom():
    """A tall flower for the bees: a stem, two leaves and a double ring of broad petals round a golden heart."""
    out = [box([0.5, 4.4, 0.5], [0, 2.2, 0], "5E9A34"), box([2.0, 0.35, 0.8], [0.9, 1.6, 0], "6FA82C", roll=20), box([2.0, 0.35, 0.8], [-0.9, 2.3, 0], "5E9A34", roll=-20)]
    out.append(box([1.2, 0.9, 1.2], [0, 4.6, 0], "D98F1E"))
    for k in range(8):
        out.append(box([1.5, 0.35, 0.8], [0, 4.95, 0], ("F06AB8", "FFB0DC")[k % 2], yaw=k * 45))
    for k in range(4):
        out.append(box([1.0, 0.3, 0.6], [0, 5.25, 0], "FFE07A", yaw=k * 45 + 22))
    return out


def wind_flag():
    """A tall pole with three streaming pennants, plum, cream and gold: the ridge's wind made visible."""
    out = [box([0.5, 8.0, 0.5], [0, 4.0, 0], BARK2), box([0.9, 0.9, 0.9], [0, 8.2, 0], GOLD)]
    for k, c in enumerate((PLUM, CREAM, GOLD)):
        out += [box([2.2, 0.9, 0.2], [1.3, 7.2 - 1.1 * k, 0], c), box([1.2, 0.6, 0.2], [2.8, 7.2 - 1.1 * k - 0.1, 0], c)]
    return out


RECIPES = {
    "MoopBurrow": {"boxes": moop_burrow()},
    "FoxDen": {"boxes": fox_den()},
    "TallDandelion": {"boxes": dandelion(True)},
    "TallDandelionB": {"boxes": dandelion(False)},
    "BeeHive": {"boxes": bee_hive()},
    "HollowLog": {"boxes": hollow_log()},
    "TunnelMouth": {"boxes": tunnel_mouth(), "light": {"color": "FFC46B", "range": 14, "brightness": 0.9, "at": [4.0, 4.4, 2.0]}},
    "LookoutRail": {"boxes": lookout_rail(), "light": {"color": "FFD36B", "range": 22, "brightness": 1.2, "at": [3.4, 6.2, -3.4]}},
    "TrailSign": {"boxes": trail_sign(MINT)},
    "TrailSignGold": {"boxes": trail_sign(GOLD)},
    "LoopSign": {"boxes": trail_sign(GOLD, True)},
    "Cairn": {"boxes": cairn()},
    "SplitTree": {"boxes": split_tree()},
    "Bramble": {"boxes": bramble()},
    "HoneyBloom": {"boxes": honey_bloom()},
    "WindFlag": {"boxes": wind_flag()},
}
