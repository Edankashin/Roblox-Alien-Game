"""Neon Nexus terrain dressing (round 17): ground kinds for the plaza's checker and neon strips, and the tower rigs that hang pipes, neon
conduits, a wall dish, ledge planters of crystals and hanging vines on the faces of the towers that stand in view. A rig is placed on the same
spot as its TowerSkin with the same yaw (0 south towers, 90 west, 270 east): its front, +Z, is the skin's lit face. Kept lean on purpose:
the world sits at its placeholderParts budget."""
from shape import box
from w3 import CY, GOLD, GOLD2, LIL, LIME, LIME2, LIME3, MAG, MAG2, NAVY, PINK, CRY, PALE, LIL2, cluster

CP = {"top": "CityWalk", "side": "CityDeck", "body": "CityDeck", "material": "Concrete", "spawn": True}
KINDS = {
    "plazaTile": dict(CP, color="6A5CA0", sideColor="5F5886", bodyColor="45426A"),
    "plazaTileL": dict(CP, color="A99BDD", sideColor="5F5886", bodyColor="45426A"),
    "plazaMag": dict(CP, color="FF4FD8", sideColor="B0309A", bodyColor="4F4A8C", material="Neon", tint=False),
}


def rig(w, h):
    f = w + 0.95
    hp = h - 10
    out = [box([0.7, hp, 0.7], [-(w - 1.3), 3 + hp / 2, f], MAG, "Metal"), box([0.5, hp - 8, 0.5], [-(w - 1.3) + 0.85, 3 + (hp - 8) / 2, f - 0.1], GOLD, "Metal"),
           box([0.3, hp, 0.3], [w - 1.4, 3 + hp / 2, w + 0.5], CY, "Neon", neon=True)]
    for y in range(9, int(hp), 12):
        out.append(box([2.0, 0.35, 1.1], [-(w - 1.3) + 0.4, y, f], GOLD, "SmoothPlastic"))
    for y in (13, 13 + 14 * (1 + int(h > 40))):
        if y < h - 6:
            out.append(box([2 * w - 1.6, 0.25, 0.3], [0, y, w + 0.55], MAG2, "Neon", neon=True))
    yd = round(h * 0.45)
    out += [box([0.4, 0.4, 1.4], [0.6, yd, w + 0.7], LIL, "Metal"), box([3.2, 3.2, 0.35], [0.6, yd + 1.6, w + 1.5], PALE, "Metal"), box([2.2, 2.2, 0.35], [0.6, yd + 1.6, w + 1.8], LIL2, "Metal"),
            box([0.3, 0.3, 1.6], [0.6, yd + 1.6, w + 2.5], GOLD, "SmoothPlastic"), box([0.5, 0.5, 0.5], [0.6, yd + 1.6, w + 3.3], CY, "Neon", neon=True)]
    for y in (15, 29, 43, 57):  # crystal planters on the gold ledges
        if y < h - 5:
            out += [box([2.6, 0.7, 1.1], [w * 0.4, y + 0.55, w + 0.9], NAVY, "Metal")] + cluster(w * 0.4, y + 0.9, w + 0.9, 0.75, (PINK, CY, CRY))[:2] + [box([1.2, 0.6, 0.9], [w * 0.4 - 0.9, y + 1.2, w + 0.9], LIME3)]
    for y in (22, 36, 50):  # lime vines on the ledge with a cyan strand and a pink bloom hanging below
        if y < h - 6:
            out += [box([2.4, 0.7, 1.0], [-w * 0.2, y + 0.55, w + 0.7], LIME2), box([0.35, 5.5, 0.3], [-w * 0.2 + 0.7, y - 2.4, w + 0.9], CY, "Neon", neon=True), box([0.4, 3.6, 0.3], [-w * 0.2 - 0.6, y - 1.5, w + 0.9], LIME3),
                    box([0.6, 0.6, 0.4], [-w * 0.2 + 0.7, y - 5.3, w + 0.9], CRY, "Neon", neon=True)]
    return out


RECIPES = {f"TowerRig{w}c{h}": {"boxes": rig(w, h)} for w, h in ((3, 30), (4, 44), (2, 26), (3, 34), (4, 48), (2, 24), (3, 36), (3, 46))}


def bed(long=5.0):
    """A cheap neon planter bed for the plaza floor: navy trough with a gold rim, lime bush, two glowing crystals and a cyan strip."""
    return [box([long, 1.0, 2.0], [0, 0.5, 0], NAVY, "Metal"), box([long + 0.3, 0.25, 2.3], [0, 1.1, 0], GOLD, "SmoothPlastic"), box([long * 0.4, 0.9, 1.3], [-long * 0.25, 1.65, 0], LIME2),
            box([0.7, 2.2, 0.7], [long * 0.15, 2.3, 0], PINK, "Neon", neon=True), box([0.55, 1.6, 0.55], [long * 0.32, 2.0, 0.2], CY, "Neon", neon=True), box([long - 0.8, 0.12, 0.12], [0, 0.5, 1.03], CY, "Neon", neon=True)]


RECIPES["NeonBed"] = {"boxes": bed(5.0)}
RECIPES["NeonBedShort"] = {"boxes": bed(3.4)}
