"""Eclipse ground dressing (round 17). The board's ground is grey-lavender ruin stone with ivory terraces and glowing paths, not saturated
violet. EclipseStone/EclipseVoid tiles are not yet in blocky_tiles, so the Stone tile mean (166,162,189) stands in: tint = wanted screen
colour x 255 / tile mean. Board stone (median of the hero's low-saturation pixels) is about 147,132,143 lit, ruin violet about 70,36,133;
the night game reads darker, so the ground aims at 100,88,128 (tint 9A8AAC), ruin stone 130,118,150."""
import json
import pathlib

RECIPES = {}
_KIT = json.loads((pathlib.Path(__file__).resolve().parent.parent / "kit.json").read_text())["kinds"]

_NEW = {
    "voidGround": {"color": "9A8AAC", "sideColor": "7A6C92", "bodyColor": "5A4E74"},
    "voidRim": {"color": "A898B8", "sideColor": "8A7CA2", "bodyColor": "665A82"},
    "voidStone": {"color": "B8AEC4", "sideColor": "9A90AE", "bodyColor": "766C90"},
    "crystalBed": {"color": "8E78B8", "sideColor": "7A66A4", "bodyColor": "5E4C86"},
    "arenaFloor": {"color": "7458B4", "sideColor": "5E46A0", "bodyColor": "4C3890"},
    "ruinIvory": {"top": "EclipseStone", "side": "EclipseStone", "body": "EclipseStone", "color": "E8DEE0", "sideColor": "C8BCCC", "bodyColor": "A096B2", "material": "Marble", "spawn": True},
}

KINDS = {k: {**_KIT.get(k, _KIT["voidStone"]), **v} for k, v in _NEW.items()}
