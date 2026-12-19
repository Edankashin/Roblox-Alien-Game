"""Frostbyte terrain (round 17). The board's cliffs are pale ice-blue faces (measured on 02_Frostbyte.jpg: ice faces ~160,185,243, mid cliff ~126,141,217,
dark strata ~92,78,151) with snow on every shelf. Studio screen colour = tile mean x tint / 255, so the PackedSnow tile (176,192,208) with tint CBDBFF
gives ~145,165,208 and the Rock tile (163,177,186) with 9090F0 gives ~92,100,175 for the darker strata. The snow floor is tinted down a step so it
stops reading white from above."""
RECIPES = {}

KINDS = {
    "iceCliff": {"top": "Snow", "side": "PackedSnow", "body": "PackedSnow", "color": "E4ECFF", "sideColor": "CBDBFF", "bodyColor": "B4C6F8", "material": "Slate", "spawn": False},
    "iceDark": {"top": "Snow", "side": "Rock", "body": "Rock", "color": "E4ECFF", "sideColor": "9090F0", "bodyColor": "8088E0", "material": "Slate", "spawn": False},
    "snowShelf": {"top": "Snow", "side": "PackedSnow", "body": "PackedSnow", "color": "E0EAFF", "sideColor": "B8CCFA", "bodyColor": "A4B8F0", "material": "Slate", "spawn": True},
    "crystalCliff": {"top": "Snow", "side": "Rock", "body": "Rock", "color": "E4ECFF", "sideColor": "A8B0FF", "bodyColor": "9090F0", "material": "Slate", "spawn": False},
    "caveRock": {"top": "Snow", "side": "Rock", "body": "Rock", "color": "E4ECFF", "sideColor": "9AA0FF", "bodyColor": "7078D8", "material": "Slate", "spawn": False},
    "snow": {"top": "Snow", "side": "SnowSide", "body": "PackedSnow", "color": "DCE6FA", "sideColor": "C4D6F2", "bodyColor": "C4D6F2", "material": "Snow", "spawn": True},
    "snowB": {"top": "Snow", "side": "SnowSide", "body": "PackedSnow", "color": "CCDAF4", "sideColor": "C4D6F2", "bodyColor": "B4C6E6", "material": "Snow", "spawn": True},
    "snowShade": {"top": "FrostShade", "side": "SnowSide", "body": "PackedSnow", "color": "D0D8F4", "sideColor": "D8DCF4", "bodyColor": "C8CEEE", "material": "Snow", "spawn": True},
    "trail": {"top": "PackedSnow", "side": "SnowSide", "body": "PackedSnow", "color": "BCCCEE", "sideColor": "C4D6F2", "bodyColor": "B4C6E6", "material": "Sand", "spawn": True},
}


# The big wall behind the falls (FallCliff, hero file w2_falls.py) is recoloured here, not edited there: the board's cliffs are pale ice-blue
# stone (measured ~126,141,217 mid, 160,185,243 lit faces), not royal blue 3B4078..5A62A8. Each tier also gets a fringe of long icicles and a
# second thin snow shelf, so every step carries snow.
import importlib.util
import pathlib

_spec = importlib.util.spec_from_file_location("w2_falls_src", pathlib.Path(__file__).with_name("w2_falls.py"))
_m = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_m)

_PALE = {"4A4F8F": "7C8CD8", "3B4078": "6C7CCB", "444A88": "8496E0", "4E559A": "93A6EA", "5A62A8": "A4B6F0"}


def _fall_cliff():
    out = []
    for b in _m.fall_cliff():
        c = dict(b)
        if c["color"] in _PALE:
            c["color"] = _PALE[c["color"]]
        out.append(c)
    for s, tiers in ((-1, ((43, 11, 0.0), (58, 18, -3.0), (68, 25, -5.5), (76, 32, -9.0))), (1, ((40, 10, 0.8), (55, 17, -1.6), (70, 24, -6.2), (75, 30, -8.2)))):
        for k, (xe, h, z) in enumerate(tiers):
            w = xe - 22
            cx = s * (22 + w / 2)
            n = max(3, int(w / 4.2))
            for i in range(n):
                x = cx - w / 2 + (i + 0.5) * w / n
                ln = 2.4 + 2.6 * ((i * 7 + k * 3) % 5) / 4
                out.append({"size": [0.8, ln, 0.8], "at": [round(x, 2), round(h - 0.2 - ln / 2, 2), round(z + 0.6, 2)], "color": "C8F2FF" if i % 2 else "A8EEFA", "material": "Ice"})
            out.append({"size": [w * 0.8, 0.8, 1.6], "at": [round(cx, 2), round(h * 0.55, 2), round(z + 0.9, 2)], "color": "EEF2FF", "material": "Snow"})
    return out


RECIPES["FallCliff"] = {"boxes": _fall_cliff()}
