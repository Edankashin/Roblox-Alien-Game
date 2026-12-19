"""Dreamdrift's Music Box hall, after 06_Dreamdrift.jpg (hero, right of centre; panel 'Music Box Hollow'): a wide squat rotunda. A lilac base with three tall
arched doors (the centre one a gold-orange sunburst), a gold balustrade ledge, a saturated violet drum ringed by six slim cream columns with a pink-white
clef, a gold cornice, a fuller magenta-violet dome with gold rim and crown, and a chunky gold wind-up key resting on the drum side."""
import math
from shape import box, turn
from w6 import CLEF, CREAM, CREAM2, GLOW, LAV, LAV2, PINK3, VIO4, dome, ring, runs, star

GOLD, GOLD2, GOLD3 = "FFC83A", "F0B028", "C98A1E"
DRUM, DRUM2, MAG, HI, CLEFC = "7B4FD0", "6A41BE", "9A6BE0", "D9B4F5", "FFD6F0"


def wall(r, y, h, n, cols, t=1.4, a0=0.0, a1=360.0, **kw):
    """Rotated wall panels round a circle of radius r (a polygon of n facets) between angles a0 and a1 (0 = +X, 90 = front +Z)."""
    out, w = [], 2 * r * math.tan(math.pi / n) * 1.06
    cnt = n if a1 - a0 >= 360 else max(1, round(n * (a1 - a0) / 360.0))
    for k in range(cnt):
        a = a0 + (a1 - a0) * (k + 0.5) / cnt
        out += turn([box([w, h, t], [0, y, r], cols[k % len(cols)], **kw)], yaw=90 - a)
    return out


def hall():
    out = [box([42, 1, 42], [0, 0.5, 0], CREAM2, collide=True), box([38, 1, 38], [0, 1.5, 0], GOLD, collide=True)]
    # round base: a 16-sided wall of lilac panels round a solid core, cream ledge and gold trim
    out += wall(16.6, 6, 8, 16, [LAV, LAV2], 1.6, collide=True) + [box([26, 8, 26], [0, 6, 0], LAV, collide=True)]
    out += [box([35, 1.0, 19], [0, 10.5, 0], CREAM, collide=True), box([19, 1.0, 35], [0, 10.5, 0], CREAM, collide=True), box([31, 1.0, 31], [0, 10.5, 0], CREAM, collide=True),
            box([35.6, 0.4, 19.6], [0, 9.9, 0], GOLD), box([19.6, 0.4, 35.6], [0, 9.9, 0], GOLD), box([32, 0.4, 32], [0, 9.9, 0], GOLD)]
    # three tall arched doors: sunburst centre, dark sides turned onto the curve
    centre = [box([6.0, 6.5, 0.6], [0, 5.9, 17.6], GLOW, "Neon"), box([4.4, 1.4, 0.6], [0, 9.4, 17.6], GLOW, "Neon"), box([2.2, 0.7, 0.6], [0, 10.1, 17.6], GLOW, "Neon"),
              box([7.2, 0.8, 0.9], [0, 9.7, 17.7], GOLD), box([0.8, 7.4, 0.9], [-3.5, 6.0, 17.7], GOLD), box([0.8, 7.4, 0.9], [3.5, 6.0, 17.7], GOLD),
              box([0.5, 7.4, 0.5], [0, 6.2, 18.1], GOLD), box([9.0, 0.5, 0.5], [0, 6.4, 18.1], GOLD),
              box([0.5, 6.0, 0.5], [-1.8, 6.4, 18.1], GOLD2, roll=14.0), box([0.5, 6.0, 0.5], [1.8, 6.4, 18.1], GOLD2, roll=-14.0)]
    out += centre
    side = [box([4.2, 5.2, 0.6], [0, 5.2, 17.6], DRUM2), box([2.8, 1.4, 0.6], [0, 8.5, 17.6], DRUM2), box([5.2, 0.7, 0.9], [0, 9.3, 17.7], GOLD),
            box([0.7, 7.0, 0.9], [-2.4, 5.9, 17.7], GOLD), box([0.7, 7.0, 0.9], [2.4, 5.9, 17.7], GOLD)]
    for a in (45, 135, 215, 325, 270):
        out += turn(side, yaw=90 - a)
    out += turn([box([1.0, 7.6, 1.0], [0, 6.0, 17.6], CREAM)], yaw=90 - 65) + turn([box([1.0, 7.6, 1.0], [0, 6.0, 17.6], CREAM)], yaw=90 - 115)
    # balustrade round the ledge
    for k in range(16):
        a = math.radians(k * 22.5)
        out.append(box([0.8, 1.4, 0.8], [15.3 * math.cos(a), 11.7, 15.3 * math.sin(a)], GOLD2))
    out += wall(15.3, 12.5, 0.5, 16, [GOLD], 0.5)
    # round drum, saturated violet, with the lit clef on its front
    out += wall(11.6, 15.0, 6.5, 12, [DRUM, DRUM2], 1.6, collide=True) + [box([16, 6.5, 16], [0, 15.0, 0], DRUM2, collide=True)]
    out += [box([8.0, 5.6, 0.5], [0, 15.0, 12.0], VIO4), box([7.2, 5.0, 0.4], [0, 15.0, 12.25], MAG)]
    out += runs(CLEF, [0, 15.0, 12.6], 0.3, 0.4, {"#": CLEFC}, neon=True)
    for a in (0, 30, 60, 120, 150, 180):
        out += turn([box([1.1, 6.6, 1.1], [0, 15.0, 13.2], CREAM), box([1.7, 0.5, 1.7], [0, 11.9, 13.2], GOLD), box([1.7, 0.6, 1.7], [0, 18.4, 13.2], GOLD)], yaw=90 - a)
    out += wall(12.4, 18.8, 0.7, 14, [GOLD], 1.6)
    # dome: three shrinking rings and a cap, gold rim and crown
    out += [box([14.6, 0.5, 6.0], [0, 19.4, 0], GOLD), box([6.0, 0.5, 14.6], [0, 19.4, 0], GOLD), box([12.6, 0.5, 12.6], [0, 19.4, 0], GOLD)]
    out += wall(7.4, 20.8, 2.4, 16, [MAG, HI], 2.6) + [box([11, 2.4, 11], [0, 20.8, 0], MAG)]
    out += wall(6.0, 23.0, 2.0, 14, [HI, MAG], 2.4) + [box([9, 2.0, 9], [0, 23.0, 0], MAG)]
    out += wall(3.6, 25.0, 2.0, 10, [MAG, "B08AF0"], 1.8) + [box([5.5, 2.0, 5.5], [0, 25.0, 0], MAG)]
    out += [box([4.0, 0.8, 4.0], [0, 26.4, 0], GOLD), box([2.6, 1.2, 2.6], [0, 27.4, 0], GOLD2), box([3.2, 0.6, 3.2], [0, 28.3, 0], GOLD), box([0.6, 1.4, 0.6], [0, 29.3, 0], GOLD)]
    out += star(0, 30.8, 0, 1.0)
    # chunky key resting on the drum's side
    out += [box([6.0, 2.0, 2.0], [14.6, 15.0, 0], GOLD2), box([1.4, 3.6, 3.6], [17.8, 15.0, 0], GOLD3)]
    for dy in (-3.4, 3.4):
        out += ring(3.2, (21.4, 15.0 + dy, 0), 8, [3.4, 2.4, 2.4], [GOLD, GOLD2])
    out += [box([16, 0.8, 2.4], [0, 2.4, 18.2], CREAM, collide=True), box([20, 0.9, 2.2], [0, 0.45, 21.5], PINK3, collide=True), box([14, 0.8, 1.6], [0, 2.8, 19.8], GOLD, collide=True)]
    return out


RECIPES = {"MusicTowerHero": {"boxes": hall(), "light": {"color": "FFD36B", "range": 50, "brightness": 1.6, "at": [0, 8, 19]}}}
