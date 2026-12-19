"""Frostbyte geyser after the board's Geyser Vent: 8 flat dark blue-grey stones with snow caps round a big glowing orange disc, a thick white-hot jet that opens into a wide
white cloud cap shaded lavender, and a wide glowing cyan melt pool round the foot."""
import math
from shape import box

SNOW = "F4F8FF"
ST = ("5A6488", "4A5478", "66708F", "424C70")
WARM = "9A6A60"


def geyser():
    out = [box([21.0, 0.2, 15.0], [0.8, 0.1, 0.4], "2FC8E0", "Ice"), box([18.0, 0.25, 12.0], [0.8, 0.12, 0.4], "5FF0FA", neon=True), box([23.0, 0.15, 8.0], [1.4, 0.08, 1.0], "2FC8E0", "Ice")]
    for k in range(8):
        a = math.radians(k * 45 + 10)
        r = 5.4 + (0.4 if k % 2 else 0.0)
        x, z = r * math.cos(a), r * math.sin(a)
        w, d, h = (4.0, 3.2, 1.5) if k % 2 == 0 else (3.4, 2.8, 1.1)
        yaw = round(-math.degrees(a), 1)
        out.append(box([w, h, d], [x, h / 2 + 0.1, z], ST[k % 4], "Slate", yaw=yaw, collide=True))
        out.append(box([w * 0.85, 0.35, d * 0.85], [x, h + 0.27, z], SNOW, "Snow", yaw=yaw))
        if k % 3 == 0:
            out.append(box([w * 0.4, h * 0.6, 0.4], [(r - 1.7) * math.cos(a), h * 0.35 + 0.1, (r - 1.7) * math.sin(a)], WARM, "Slate", yaw=yaw + 90))
    out += [box([9.0, 0.4, 9.0], [0, 0.3, 0], "B4601A", "Slate"), box([8.0, 0.5, 8.0], [0, 0.5, 0], "FF8A18", neon=True), box([5.0, 0.8, 5.0], [0, 0.95, 0], "FFB030", neon=True)]
    out += [box([2.7, 4.0, 2.7], [0, 3.1, 0], "FFE9A8", neon=True), box([2.8, 2.8, 2.8], [0, 6.4, 0], "FFF8F0", "SmoothPlastic"), box([3.2, 2.0, 3.0], [0.1, 8.3, 0], "EFE9FA", "SmoothPlastic")]
    for x, y, z, w, h, c in ((-2.6, 5.6, 0.6, 2.6, 1.8, "CFCAE6"), (2.7, 4.6, -0.4, 2.8, 1.6, "DAD5EE")):
        out.append(box([w, h, w * 0.9], [x, y, z], c, "SmoothPlastic"))
    out += [box([9.0, 1.8, 8.0], [0, 9.8, 0], "E4DEF4", "SmoothPlastic"), box([8.0, 2.0, 7.0], [-0.4, 11.6, 0.3], "FFFFFF", "SmoothPlastic"), box([6.2, 1.6, 5.6], [0.6, 13.3, -0.2], "F0ECFC", "SmoothPlastic"),
            box([4.4, 1.4, 4.0], [-0.8, 14.7, 0.2], "D8D2EC", "SmoothPlastic"), box([4.4, 1.6, 3.8], [4.6, 11.0, 0.8], "CCC6E4", "SmoothPlastic"), box([4.0, 1.4, 3.6], [-4.6, 10.4, -0.6], "C8C2E0", "SmoothPlastic")]
    return out


RECIPES = {"GeyserRing": {"boxes": geyser()}}
