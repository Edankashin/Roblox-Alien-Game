"""Dreamdrift's set pieces, after media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg: the music-box pavilion with its dome and
clef window, giant gold gears and keys, crescent arches, winding floating stairs, toy-block gates, real-swirl lollipops, star lamps, cloud banks,
gumdrops, icing drips and aqua falls for the candy cliffs. Toybox colours: pink, coral, mint, cream, violet, gold. No trees."""
import math
from shape import arc, box, turn

PINK, PINK2, PINK3 = "F4559A", "FF86B8", "FFC2DC"
CORAL, CORAL2 = "FF6F5E", "E04A55"
MINT, MINT2, MINT3 = "3FD9A8", "8CEBCB", "C8F7E6"
CREAM, CREAM2, CREAM3 = "FFF3DC", "F2DDB8", "DFC594"
VIO, VIO2, VIO3, VIO4 = "5A34B8", "7C52DC", "A27CF0", "C9B0FF"
LAV, LAV2 = "C9A8F2", "DCC2FA"
GOLD, GOLD2, GOLD3 = "F2B43C", "DE9A28", "B8741E"
GLOW, GLOWP, AQUA = "FFA040", "FF9CE0", "6FF2FF"
SKY, WHITE = "FFFFFF", "FFF8FD"


def runs(rows, at, cell, depth, pal, neon=False, material="SmoothPlastic", **kw):
    """Bitmap rows (top first; '.' empty, letters from `pal`) as boxes facing +Z, horizontal runs merged; `at` = centre of the bitmap."""
    out, h, w = [], len(rows), max(len(r) for r in rows)
    for j, row in enumerate(rows):
        i = 0
        while i < len(row):
            c = row[i]
            if c == ".":
                i += 1
                continue
            k = i
            while k < len(row) and row[k] == c:
                k += 1
            out.append(box([(k - i) * cell, cell, depth], [at[0] + ((i + k) / 2 - w / 2) * cell, at[1] + (h / 2 - j - 0.5) * cell, at[2]], pal[c],
                           "Neon" if neon else material, **kw))
            i = k
    return out


def ring(r, centre, n, size, colours, material="SmoothPlastic", **kw):
    return arc(r, centre, 0, 360, n, size, colours, material, **kw)


def dome(y, base, layers, colours, h=1.1, band=GOLD):
    """A stepped round dome: each layer a square core and two crossed bars, shrinking; a gold band every third."""
    out = []
    for k in range(layers):
        s = base * (1 - ((k + 0.5) / (layers + 0.6)) ** 2.2) ** 0.5 * 0.98
        c = colours[k % len(colours)]
        yy = y + k * h + h / 2
        out += [box([s, h, s * 0.62], [0, yy, 0], c), box([s * 0.62, h * 0.98, s], [0, yy, 0], c), box([s * 0.84, h * 0.96, s * 0.84], [0, yy, 0], c)]
        if k % 3 == 2 and s > 2.5:
            out += [box([s + 0.35, 0.28, s * 0.62 + 0.35], [0, yy + h / 2 + 0.05, 0], band), box([s * 0.62 + 0.35, 0.26, s + 0.35], [0, yy + h / 2 + 0.05, 0], band), box([s * 0.84 + 0.3, 0.24, s * 0.84 + 0.3], [0, yy + h / 2 + 0.05, 0], band)]
    return out


def star(x, y, z, s=1.0, c=GLOW):
    """A five-pointed pixel star (board 06): a plain plus read as a church cross on the tower."""
    return [box([w * s, h * s, 0.8 * s], [x + dx * s, y + dy * s, z], c, "Neon") for dx, dy, w, h in
            ((0, 1.1, 0.7, 0.8), (0, 0.35, 2.8, 0.75), (0, -0.3, 1.7, 0.6), (-0.75, -0.95, 0.7, 0.75), (0.75, -0.95, 0.7, 0.75))]


def column(x, z, h, c=CREAM, cap=GOLD, w=1.6):
    return [box([w + 1.2, 0.7, w + 1.2], [x, 0.35, z], cap), box([w, h, w], [x, 0.7 + h / 2, z], c), box([w * 0.6, h, w * 0.6], [x, 0.7 + h / 2, z], CREAM2),
            box([w + 1.4, 0.8, w + 1.4], [x, h + 1.1, z], cap), box([w + 0.6, 0.5, w + 0.6], [x, h + 1.75, z], GOLD2)]


CLEF = ["....##...", "...#..#..", "...#..#..", "...#..#..", "...#.##..", "...###...", "..###....", ".###.....", ".#..####.", "#..#.#..#", "#..#.#..#", "#...##..#", ".#...#.#.", "..#####..", ".....#...", "..#..#...", "..###...."]


def music_tower(compact=False):
    out = [box([30, 1, 30], [0, 0.5, 0], CREAM2, collide=True), box([26, 1, 26], [0, 1.5, 0], GOLD, collide=True)] if not compact else []
    out += [box([22.5, 1, 22.5], [0, 2.5, 0], CREAM, collide=True), box([19, 1, 19], [0, 3.5, 0], PINK3, collide=True)]
    out += [box([15, 11, 15], [0, 9.5, 0], LAV, collide=True),  # square: a turned second body buried the clef and the door
            box([16.2, 0.9, 16.2], [0, 4.55, 0], GOLD), box([16.2, 0.9, 16.2], [0, 14.5, 0], GOLD), box([14.9, 0.7, 17], [0, 14.5, 0], GOLD2), box([17, 0.7, 14.9], [0, 14.5, 0], GOLD2)]
    # four faces: arched lit window, clef panel on the front, pink corner ribs
    win = [box([3.2, 5.0, 0.5], [-4.2, 9.5, 7.7], GLOW, "Neon"), box([2.2, 1.0, 0.5], [-4.2, 12.4, 7.7], GLOW, "Neon"), box([4.0, 0.6, 0.7], [-4.2, 12.9, 7.75], GOLD),
           box([0.5, 6.0, 0.7], [-6.3, 9.7, 7.75], GOLD), box([0.5, 6.0, 0.7], [-2.1, 9.7, 7.75], GOLD),
           box([3.2, 5.0, 0.5], [4.2, 9.5, 7.7], GLOW, "Neon"), box([2.2, 1.0, 0.5], [4.2, 12.4, 7.7], GLOW, "Neon"), box([4.0, 0.6, 0.7], [4.2, 12.9, 7.75], GOLD),
           box([0.5, 6.0, 0.7], [2.1, 9.7, 7.75], GOLD), box([0.5, 6.0, 0.7], [6.3, 9.7, 7.75], GOLD)]
    for yaw in (0, 90, 180, 270):
        out += turn(win, yaw=yaw)
    out += [box([4.2, 9.4, 0.5], [0, 9.6, 7.7], VIO, collide=False), box([2.8, 2.0, 0.6], [0, 5.9, 7.8], GOLD3), box([3.4, 0.5, 0.7], [0, 7.0, 7.8], GOLD)]
    out += runs(CLEF, [0, 10.7, 8.0], 0.4, 0.4, {"#": GLOWP}, neon=True)
    out += [box([1.2, 6.0, 1.2], [-7.4, 9.5, -7.4], PINK), box([1.2, 6.0, 1.2], [7.4, 9.5, -7.4], PINK), box([1.2, 6.0, 1.2], [-7.4, 9.5, 7.4], PINK),
            box([1.2, 6.0, 1.2], [7.4, 9.5, 7.4], PINK)]
    for x, z in ((-10.5, -10.5), (10.5, -10.5), (-10.5, 10.5), (10.5, 10.5)):
        out += column(x, z, 11)
        out += star(x, 15.6, z, 0.6)
    # dome, drum ring, spire
    out += [box([14.2, 0.8, 14.2], [0, 15.3, 0], CREAM), box([12.8, 0.8, 14.8], [0, 15.3, 0], CREAM2)]
    out += dome(15.7, 13.4, 11, [LAV2, PINK3, LAV, PINK2], 1.05)
    out += [box([0.9, 5.5, 0.9], [0, 29.5, 0], GOLD), box([2.2, 0.6, 2.2], [0, 27.3, 0], GOLD2, yaw=45)]
    out += star(0, 33.2, 0, 1.3)
    # a winding-key on the dome's back and gold ribs on its front
    for k in range(4):
        out.append(box([0.5, 7.5 - k * 1.1, 0.5], [(-3.2 + 6.4 * (k % 2)) * (1 - k * 0.12), 20.5, 5.2 - k * 0.4], GOLD2, roll=(k - 1.5) * 22))
    # the wind-up key on its side: a shaft and a figure-eight bow
    out += [box([5.0, 1.2, 1.2], [9.8, 10.5, 0], GOLD2), box([1.0, 2.6, 2.6], [8.2, 10.5, 0], GOLD3)]
    for dy in (-2.9, 2.9):
        out += ring(2.3, (14.2, 10.5 + dy, 0), 8, [2.0, 1.4, 1.4], [GOLD, GOLD2])
    # entrance steps and a lit door
    out += [box([6.5, 0.6, 2.4], [0, 4.2, 8.9], CREAM2, collide=True), box([5.5, 0.6, 2.0], [0, 4.8, 8.7], CREAM), box([4.2, 0.4, 1.4], [0, 5.3, 8.4], GOLD)]
    return out


def music_box():
    """A small music-box gazebo: lilac drum, four gold posts, a pink-violet dome and a lit clef."""
    out = [box([8, 0.8, 8], [0, 0.4, 0], CREAM2, collide=True), box([6.6, 0.8, 6.6], [0, 1.2, 0], GOLD, collide=True), box([5.2, 2.6, 5.2], [0, 2.9, 0], LAV, collide=True), box([6.0, 0.5, 6.0], [0, 4.4, 0], GOLD)]
    for x, z in ((-2.8, -2.8), (2.8, -2.8), (-2.8, 2.8), (2.8, 2.8)):
        out += [box([0.7, 3.6, 0.7], [x, 3.4, z], GOLD), box([1.1, 0.4, 1.1], [x, 5.3, z], CREAM)]
    out += runs(CLEF, [0, 3.0, 2.65], 0.15, 0.25, {"#": GLOWP}, neon=True)
    out += dome(5.6, 7.0, 4, [PINK2, LAV2], 0.9)
    out += [box([0.35, 2.0, 0.35], [0, 10.4, 0], GOLD)] + star(0, 11.7, 0, 0.55)
    return out


def gear(r, teeth, thick, cols, y0=None):
    """An upright gold gear in the XY plane: toothed rim, spokes, hub with a lit centre."""
    cy = r * 0.8 if y0 is None else y0
    out = ring(r * 0.78, (0, cy, 0), teeth, [r * 0.42, r * 0.26, thick], cols)
    out += arc(r, (0, cy, 0), 0, 360, teeth, [r * 0.2, r * 0.16, thick * 0.9], [cols[1], cols[2]])
    for k, a in enumerate((0, 45, 90, 135)):
        out.append(box([r * 1.45, r * 0.12, thick * 0.6], [0, cy, 0], cols[(k + 1) % 3], roll=float(a)))
    out += [box([r * 0.42, r * 0.42, thick * 1.1], [0, cy, 0], cols[2], roll=45.0), box([r * 0.2, r * 0.2, thick * 1.2], [0, cy, 0], GLOW, "Neon", roll=45.0)]
    return out


def giant_key():
    """A gold wind-up key standing in the ground: a trefoil bow with a lit gem, a long shaft, toothed bit."""
    out = [box([2.4, 0.8, 2.4], [0, 0.4, 0], GOLD3)]
    out += [box([1.2, 10.0, 1.2], [0, 5.8, 0], GOLD), box([0.5, 10.0, 0.5], [0.3, 5.8, 0.4], GOLD2), box([2.0, 0.7, 1.3], [0, 11.0, 0], GOLD2)]
    for yy, w in ((2.4, 2.6), (3.8, 1.8), (5.2, 2.2)):
        out.append(box([w, 0.9, 1.0], [w / 2 + 0.2, yy, 0], GOLD2))
    for dx, dy in ((0, 3.6), (-3.1, 0.2), (3.1, 0.2), (0, -3.2)):
        out += ring(1.9, (dx, 15.4 + dy, 0), 10, [1.2, 0.9, 1.3], [GOLD, GOLD2, GOLD3]) if dy > 0 else []
    out += ring(3.6, (0, 15.2, 0), 18, [1.7, 1.3, 1.3], [GOLD, GOLD2, GOLD3])
    out += [box([2.6, 2.6, 1.0], [0, 15.2, 0], GLOWP, "Neon", roll=45.0), box([1.4, 1.4, 1.1], [0, 15.2, 0], SKY, "Neon", roll=45.0)]
    return out


def crescent(R, thick, n, cols, a0, a1, cy=0.0, depth=2.0, material="SmoothPlastic"):
    out = []
    for k in range(n):
        f = (k + 0.5) / n
        a = a0 + (a1 - a0) * f
        t = 0.8 + thick * math.sin(math.pi * f)
        rr = R - t / 2
        x, y = rr * math.cos(math.radians(a)), cy + rr * math.sin(math.radians(a))
        out.append(box([(a1 - a0) / n * math.pi / 180 * R * 1.12, t, depth], [x, y, 0], cols[k % len(cols)], material, roll=(a + 90) % 360))
    return out


def crescent_arch():
    """A tall gold crescent gate standing on two cream pedestals; lit stars swing on strings from its curve."""
    out = crescent(12.5, 2.2, 22, [GOLD, GOLD2, GOLD], -8, 188, 12.5, 2.0)
    out += [box([4.2, 1.0, 4.2], [-12.5, 0.5, 0], CREAM2, collide=True), box([3.2, 1.0, 3.2], [-12.5, 1.5, 0], GOLD3), box([4.2, 1.0, 4.2], [12.5, 0.5, 0], CREAM2, collide=True),
            box([3.2, 1.0, 3.2], [12.5, 1.5, 0], GOLD3)]
    for x, ln in ((-5.5, 5.5), (0.5, 7.5), (6.0, 4.6)):
        out += [box([0.18, ln, 0.18], [x, 24.2 - ln / 2 - 0.8, 0], CREAM3)] + star(x, 24.2 - ln - 1.0, 0, 0.7, (GLOW, GLOWP, GLOW)[int(abs(x)) % 3])
    return out


def sky_crescent():
    out = crescent(10, 4.6, 24, ["FFE27A", "FFF0A0", "FFD04A"], 25, 335, 0, 1.5, "Neon")
    return out + star(11, 4, 0, 0.8) + star(15, -3, 0, 0.5)


def stair_spiral(pink=False):
    """Winding floating stairs round a gold post: cream treads that climb, lilac undersides, a gold rail and star lamps."""
    out = [box([1.2, 16.0, 1.2], [0, 8.0, 0], GOLD, collide=False), box([3.0, 0.8, 3.0], [0, 0.4, 0], CREAM2)] + star(0, 17.0, 0, 0.9)
    for k in range(16):
        a = math.radians(k * 24)
        x, z = math.cos(a) * 3.3, math.sin(a) * 3.3
        out += [box([4.6, 0.5, 2.2], [x, 0.9 + k * 0.95, z], ((PINK2, PINK3) if pink else (CREAM, CREAM2))[k % 2], collide=True, yaw=(-k * 24) % 360), box([3.6, 0.5, 1.6], [x, 0.45 + k * 0.95, z], (VIO3, PINK2)[k % 2], yaw=(-k * 24) % 360)]
        if k % 3 == 0:
            xr, zr = math.cos(a) * 5.7, math.sin(a) * 5.7
            out += [box([0.35, 1.6, 0.35], [xr, 1.9 + k * 0.95, zr], GOLD2), box([0.6, 0.6, 0.6], [xr, 2.9 + k * 0.95, zr], GLOW, "Neon", roll=45.0)]
    return out


def toy_gate():
    """A toy-block gate: stacked coral, mint and violet cubes either side, a cream lintel and a lit star; opening 8 studs."""
    out = []
    for s, x in ((1, 5.8), (-1, -5.8)):
        out += [box([3.6, 3.6, 3.6], [x, 1.8, 0], CORAL, collide=True), box([3.4, 3.4, 3.4], [x + s * 0.2, 5.3, 0], MINT, collide=True, yaw=14.0 * s),
                box([3.0, 3.0, 3.0], [x, 8.5, 0], VIO2, collide=True, yaw=-10.0 * s), box([1.6, 0.4, 3.7], [x, 1.8, 0], CREAM), box([3.7, 0.4, 1.6], [x, 5.3, 0], CREAM, yaw=14.0 * s)]
    out += [box([15.6, 1.4, 3.2], [0, 10.7, 0], CREAM, collide=True), box([15.8, 0.5, 3.4], [0, 11.6, 0], GOLD), box([5.0, 2.4, 3.0], [0, 12.9, 0], PINK2), box([3.0, 1.6, 3.0], [0, 14.7, 0], GOLD)]
    out += star(0, 17.0, 0, 0.9) + star(-5.8, 11.0, 0, 0.6) + star(5.8, 11.0, 0, 0.6)
    return out


def toy_blocks():
    """A tumbled stack of toy blocks with a lit gravity arrow on top (the board's gravity marker)."""
    out = [box([3.4, 3.4, 3.4], [0, 1.7, 0], PINK, collide=True), box([3.0, 3.0, 3.0], [0.4, 4.9, -0.2], MINT, collide=True, yaw=21.0), box([2.6, 2.6, 2.6], [-0.2, 7.7, 0.1], VIO2, yaw=-12.0),
           box([3.5, 0.5, 3.5], [0, 1.7, 0], CREAM, yaw=45.0)]
    # an up arrow: a short thin shaft under three steps that narrow (a shaft with one bar read as a cross)
    out += [box([0.8, 1.3, 0.6], [-0.2, 9.7, 0.1], AQUA, "Neon")] + [box([w, 0.65, 0.6], [-0.2, 10.6 + 0.62 * k, 0.1], AQUA, "Neon") for k, w in enumerate((3.4, 2.2, 1.0))]
    return out


def swirl_rows(n, c1, c2, turns=1.6):
    rows = []
    for j in range(n):
        row = ""
        for i in range(n):
            dx, dy = i - (n - 1) / 2, (n - 1) / 2 - j
            r = math.hypot(dx, dy)
            if r > n / 2 - 0.15:
                row += "."
                continue
            band = math.floor(r * 0.95 + math.atan2(dy, dx) / (2 * math.pi) * turns * 2) % 2
            row += c1 if band == 0 else c2
        rows.append(row)
    return rows


def lollipop(c1, c2, c3, lean=0.0):
    """A real swirl lollipop on a striped stick, a bow at the head; the disc is 2-sided so it reads from every side."""
    n, cell = 7, 1.15
    rows = swirl_rows(n, "a", "b")
    out = [box([0.7, 7.0, 0.7], [0, 3.5, 0], CREAM, collide=True), box([0.72, 0.9, 0.72], [0, 1.2, 0], c3), box([0.72, 0.9, 0.72], [0, 3.2, 0], c3), box([0.72, 0.9, 0.72], [0, 5.2, 0], c3),
           box([1.8, 0.8, 1.8], [0, 0.4, 0], c3)]
    out += runs(rows, [0, 7.0 + n * cell / 2, 0], cell, 0.9, {"a": c1, "b": c2})
    out += [box([n * cell * 0.5, n * cell * 0.5, 0.5], [0, 7.0 + n * cell / 2, 0], c1, yaw=0.0), box([1.0, 0.6, 1.0], [0, 7.2, 0], GOLD)]
    return out


def lollipop_b():
    return lollipop(MINT, CREAM, PINK)


def lamp():
    """A gold star lamp: a twisted post on a cream foot, a ribbon curl, a lit star in a cage."""
    out = [box([1.8, 0.7, 1.8], [0, 0.35, 0], CREAM2, collide=True), box([0.7, 5.0, 0.7], [0, 3.1, 0], GOLD, collide=True), box([0.5, 4.0, 0.5], [0.25, 3.0, 0.2], GOLD2),
           box([1.5, 0.5, 1.5], [0, 5.8, 0], GOLD3), box([0.35, 1.2, 0.35], [-0.7, 6.4, 0], GOLD), box([0.35, 1.2, 0.35], [0.7, 6.4, 0], GOLD), box([0.5, 0.5, 2.0], [0, 3.6, 0], PINK2, yaw=20.0)]
    return out + star(0, 7.4, 0, 0.8)


def cloud_puff():
    """A fluffy cloud: small round lobes (each a cross of two blocks) heaped three high, lilac below, white on top."""
    out = []
    for x, y, z, w, c in ((-2.6, 0.9, 0.2, 2.8, "E6D0F6"), (0.2, 1.1, 0.5, 3.6, "F0DDF8"), (2.8, 0.9, -0.2, 2.8, "E6D0F6"), (-1.0, 2.6, 0, 2.6, "FBEEFD"), (1.3, 2.4, 0.1, 2.2, "FBEEFD")):
        out += [box([w, w * 0.62, w * 0.7], [x, y, z], c, collide=(y < 2)), box([w * 0.7, w * 0.7, w], [x, y + 0.1, z], c)]
    return out + [box([1.7, 1.2, 1.7], [-0.2, 3.9, 0], "FFFFFF")]


def _old_bank():
    """A broad cloud bank for the sea's rim and the sky: long white banks with pink and lilac shadow, stepped like piled puffs."""
    out = [box([18, 1.6, 7], [0, 0.8, 0], "F0D4F2", collide=True), box([14, 2.2, 6], [-1, 2.6, 0.2], PINK3, collide=True), box([12, 2.6, 5.6], [0.5, 4.6, 0], WHITE),
           box([8, 2.2, 5], [-3, 6.4, -0.2], SKY), box([7, 2.8, 4.6], [3.2, 6.8, 0.2], WHITE), box([4.6, 1.8, 3.6], [-1, 8.4, 0], SKY), box([6, 1.8, 4], [-8, 2.0, 0.6], WHITE), box([5, 1.6, 3.6], [8.5, 1.8, -0.3], PINK3)]
    return out


def gumdrop(c1, c2, c3):
    """A gumdrop: a glossy two-colour dome of stepped blocks with sugar sprinkles."""
    out = [box([4.0, 1.4, 4.0], [0, 0.7, 0], c2, collide=True), box([3.4, 1.4, 3.4], [0, 2.1, 0], c1, collide=True), box([2.4, 1.2, 2.4], [0, 3.4, 0], c1), box([1.2, 0.8, 1.2], [0, 4.4, 0], c3)]
    for x, y, z in ((1.7, 2.2, 0.4), (-1.7, 1.2, -0.5), (0.5, 3.4, 1.2), (-0.8, 2.8, -1.3)):
        out.append(box([0.5, 0.5, 0.5], [x, y, z], CREAM, "Neon" if y > 3 else "SmoothPlastic", roll=30.0))
    return out


def candy_arch():
    """A candy-cane arch: chunky pink and cream stripes, a gold bow and a lit star."""
    out = []
    for s in (-1, 1):
        for k in range(7):
            out.append(box([1.6, 1.0, 1.6], [s * 3.4, 0.5 + k, 0], (PINK, CREAM)[k % 2], collide=True))
    for k in range(7):
        a = math.radians(180 - 25 * k)
        out.append(box([1.7, 1.7, 1.6], [3.4 * math.cos(a) * 1.0, 7.2 + 1.9 * math.sin(a), 0], (PINK, CREAM)[k % 2], roll=(math.degrees(a) + 90) % 360))
    return out + [box([1.4, 1.0, 1.4], [0, 9.6, 0], GOLD)] + star(0, 11.0, 0, 0.7)


def ribbon_post():
    return [box([1.2, 0.6, 1.2], [0, 0.3, 0], CREAM2, collide=True), box([0.5, 3.0, 0.5], [0, 2.0, 0], GOLD, collide=True), box([2.2, 0.5, 0.5], [0, 3.8, 0], PINK), box([0.5, 0.5, 2.2], [0, 3.8, 0], PINK2),
            box([0.7, 0.7, 0.7], [0, 3.8, 0], GOLD)]


def moon_swing():
    """A gold crescent with a seat swinging from two ropes."""
    out = crescent(4.5, 1.8, 10, [GOLD, GOLD2], 15, 165, 5.5, 1.0)
    out += [box([0.15, 4.2, 0.15], [-2.2, 3.4, 0], CREAM3), box([0.15, 4.2, 0.15], [2.2, 3.4, 0], CREAM3), box([4.6, 0.6, 1.4], [0, 1.2, 0], PINK2, collide=True)]
    out += [box([0.5, 3.0, 0.5], [-4.6, 1.5, 0], GOLD3, collide=True), box([0.5, 3.0, 0.5], [4.6, 1.5, 0], GOLD3, collide=True)]
    return out + star(0, 11.2, 0, 0.5)


def float_note():
    out = [box([1.2, 1.2, 0.6], [0, 0.6, 0], GLOWP, "Neon", roll=30.0), box([0.4, 3.4, 0.6], [0.6, 2.6, 0], GLOWP, "Neon"), box([1.6, 0.6, 0.6], [1.2, 4.2, 0], GLOWP, "Neon", roll=-25.0)]
    return out


def cloud_bounce():
    """A cloud bounce pad: a round white cushion with a lit aqua ring and an up arrow."""
    out = [box([5.6, 0.6, 5.6], [0, 0.3, 0], PINK3), box([4.6, 0.6, 4.6], [0, 0.9, 0], WHITE, yaw=45.0), box([4.6, 0.6, 4.6], [0, 0.9, 0], WHITE)]
    out += [box([3.6, 0.3, 3.6], [0, 1.3, 0], AQUA, "Neon"), box([3.0, 0.35, 3.0], [0, 1.31, 0], WHITE), box([0.6, 0.4, 1.6], [0, 1.55, 0], AQUA, "Neon"), box([1.6, 0.4, 0.6], [0, 1.55, 0.6], AQUA, "Neon", yaw=0.0)]
    return out


def _old_icing():
    """Hangs from a candy cliff's lip: a cream icing cap with drips of uneven length and a pink sprinkle."""
    out = [box([5.2, 0.7, 1.8], [0, 0.35, 0], CREAM), box([4.0, 0.5, 2.0], [0.3, 0.95, 0], WHITE), box([5.4, 0.5, 1.9], [0, -0.2, 0.05], CREAM)]
    for x, ln, w in ((-2.2, 2.6, 0.9), (-1.0, 1.4, 0.8), (0.2, 3.6, 1.0), (1.3, 2.0, 0.8), (2.3, 3.0, 0.9)):
        out += [box([w, ln, 0.5], [x, -0.4 - ln / 2, 0.75], CREAM), box([w * 0.85, 0.4, 0.55], [x, -0.4 - ln - 0.1, 0.78], CREAM2)]
    out += [box([0.4, 0.4, 0.4], [-1.6, 1.4, 0.2], PINK, roll=20.0), box([0.4, 0.4, 0.4], [1.8, 1.4, 0.4], MINT, roll=40.0), box([0.4, 0.4, 0.4], [0.2, 1.4, -0.2], CORAL, roll=10.0)]
    return out


def icing(longest=4.5):
    """Hangs from a candy cliff's lip: a pale icing cap and three uneven tongues of white-pink icing."""
    k = longest / 4.5
    out = [box([5.6, 0.8, 2.0], [0, 0.3, 0.1], "FFDDF0")]
    for x, ln, w in ((-1.9, 2.0 * k + 0.3, 1.2), (0.0, 4.5 * k, 1.5), (1.9, 3.0 * k, 1.2)):
        out.append(box([w, ln, 0.7], [x, -0.1 - ln / 2, 0.8], "FFF1FA" if ln > 2.5 else "FFDDF0"))
    return out


def aqua_fall():
    """A broad candy-cliff waterfall: a lit aqua sheet 9 wide, 6 long, white streaks, foam cap and splash."""
    return [box([10.0, 1.0, 2.2], [0, 0.3, 0.5], "DFFBFF"), box([9.0, 6.0, 0.5], [0, -2.8, 0.6], AQUA, "Neon"), box([0.8, 6.0, 0.6], [-2.4, -2.8, 0.7], "DFFBFF", "Neon"),
            box([0.6, 4.6, 0.6], [1.2, -2.1, 0.7], "DFFBFF", "Neon"), box([0.6, 5.2, 0.6], [3.2, -2.4, 0.7], "DFFBFF", "Neon"), box([11.0, 0.9, 2.6], [0, -5.8, 1.1], WHITE),
            box([8.0, 0.7, 3.2], [0.4, -5.3, 1.3], "CFF7FF")]


def cloud_bank():
    """Rounded stepped cloud puffs piled along a wall: pink-white to white, three tiers, lobes at the ends."""
    out = [box([20, 1.6, 7], [0, 0.8, 0], "E9CDF5", collide=True), box([15, 2.0, 6], [-1, 2.4, 0.1], "F3DDF8", collide=True), box([11, 2.2, 5.2], [0.5, 4.4, 0], "FBEBFC"),
           box([6.5, 1.8, 4.2], [-2.5, 6.2, 0], "FFF3FF"), box([5, 1.6, 4], [3, 6.0, 0], "FFF3FF"), box([6, 1.8, 4.2], [-9.5, 1.5, 0.4], "F3DDF8"), box([5, 1.6, 4], [9.5, 1.4, -0.3], "F3DDF8"),
           box([3.4, 1.2, 3], [-12, 0.8, 0.6], "FBEBFC"), box([3.4, 1.2, 3], [12, 0.8, -0.2], "FBEBFC")]
    return out


def star_tile():
    return [box([1.6, 0.16, 0.5], [0, 0.08, 0], GOLD), box([0.5, 0.16, 1.6], [0, 0.08, 0], GOLD), box([0.7, 0.2, 0.7], [0, 0.1, 0], GLOW, "Neon", yaw=45.0)]


def star_post():
    return [box([1.0, 0.5, 1.0], [0, 0.25, 0], CREAM2), box([0.5, 3.2, 0.5], [0, 2.1, 0], GOLD)] + star(0, 4.3, 0, 0.55)


def star_column():
    """A white column with a gold base and capital and a lit star on top."""
    return [box([2.6, 0.7, 2.6], [0, 0.35, 0], GOLD, collide=True), box([1.7, 6.0, 1.7], [0, 3.7, 0], "FFFFFF", collide=True), box([1.0, 6.0, 1.0], [0, 3.7, 0], CREAM, yaw=45.0),
            box([2.8, 0.7, 2.8], [0, 7.05, 0], GOLD)] + star(0, 8.6, 0, 0.8)


def pink_tree():
    """A cotton-candy tree: a candy-striped trunk under stepped puffs of lilac, mint and peach."""
    out = [box([1.5, 1.0, 1.5], [0, 0.5 + k, 0], (PINK, CREAM)[k % 2], collide=(k < 2)) for k in range(5)]
    out += [box([1.0, 1.0, 1.0], [0.2, 5.5, 0], PINK2)]
    out += [box([6.6, 1.6, 6.6], [0.2, 6.6, 0], "B99CF2"), box([5.4, 1.6, 5.4], [0.2, 8.1, 0], "8CEBCB"), box([3.6, 1.4, 3.6], [0.2, 9.5, 0], "FFC8A8"),
            box([2.4, 1.2, 2.4], [-2.6, 5.6, 2.0], "FFC8A8"), box([2.4, 1.2, 2.4], [3.0, 5.8, -2.0], "8CEBCB"), box([1.2, 0.9, 1.2], [0.2, 10.6, 0], "FFF3FF")]
    return out


def sky_islet(kind=0):
    """A small hanging island for the high scenery: a mint top (no grass-heavy islands, START_HERE), brown-violet rock in tapering tiers, a pink tree or a column."""
    out = [box([10, 1.2, 10], [0, -0.6, 0], "B8F2D2"), box([10.4, 0.6, 10.4], [0, -1.5, 0], "84DDB8"), box([8.4, 2.0, 8.4], [0, -2.8, 0], "E0A8D4"), box([6.2, 2.0, 6.2], [0, -4.8, 0], "B492E4"),
           box([4.0, 2.0, 4.0], [0, -6.8, 0], "E0A8D4"), box([2.0, 2.0, 2.0], [0, -8.8, 0], "B492E4"), box([1.4, 0.5, 1.4], [3.0, 0.15, 3.0], "FFE27A", "Neon", roll=45.0)]
    out += [box([6.0, 1.8, 4.0], [-4.2, -2.6, 4.0], WHITE), box([5.0, 1.6, 4.4], [4.6, -3.4, -3.0], WHITE), box([4.0, 1.4, 3.6], [3.6, -2.4, 4.4], "F4E6FF")]
    if kind == 0:
        out += turn(pink_tree(), at=(0, 0, 0), scale=0.9)
    elif kind == 1:
        out += turn(star_column(), at=(-2.5, 0, 0)) + turn(star_column(), at=(2.5, 0, 0))
    else:
        out += turn(pink_tree(), at=(-2, 0, -1), scale=0.7) + turn(star_column(), at=(2.8, 0, 1.5), scale=0.8)
    return out


def _old_aqua():
    """A candy-cliff waterfall seen from the front: a lit aqua sheet 6 studs long with white streaks, a foam cap and a splash."""
    out = [box([3.6, 0.9, 1.4], [0, 0.3, 0.4], AQUA, "Neon"), box([2.8, 6.0, 0.5], [0, -2.8, 0.6], AQUA, "Neon"), box([0.5, 6.0, 0.6], [-0.7, -2.8, 0.7], "DFFBFF", "Neon"),
           box([0.35, 4.4, 0.6], [0.8, -2.0, 0.7], "DFFBFF", "Neon"), box([4.2, 0.8, 2.0], [0, -5.8, 1.1], WHITE), box([3.0, 0.7, 2.4], [0.4, -5.4, 1.2], "CFF7FF")]
    return out


def sugar_crystal():
    """A cluster of lit sugar crystals, mint, pink and gold."""
    out = [box([3.2, 0.8, 3.2], [0, 0.4, 0], CREAM2, collide=True)]
    for x, z, h, c, r in ((0, 0, 4.6, MINT2, 12.0), (1.1, 0.6, 3.0, PINK2, -16.0), (-1.1, 0.4, 3.4, GLOWP, 8.0), (0.3, -0.9, 2.4, "FFE27A", 20.0)):
        out += [box([1.2, h, 1.2], [x, 0.8 + h / 2, z], c, "Neon", yaw=r), box([0.8, 0.9, 0.8], [x, 0.8 + h + 0.4, z], c, "Neon", yaw=r + 45)]
    return out


def rainbow():
    """A rainbow arc of six bands, thick enough to read from the camp."""
    cols = [CORAL, "FFA94A", "FFE04A", MINT, "5AB8FF", VIO3]
    out = []
    for i, c in enumerate(cols):
        out += arc(11 - i * 1.5, (0, 0, 0), 0, 180, 16 - 2 * i, [2.0, 1.5, 1.6], [c])
    return out + [box([5, 1.4, 3], [-9, 0.6, 0], WHITE), box([5, 1.4, 3], [9, 0.6, 0], WHITE), box([3, 1.2, 2], [-9.5, 1.8, 0], PINK3), box([3, 1.2, 2], [9.5, 1.8, 0], PINK3)]


def dream_isle(kind=0):
    """A big floating toy island for the hall's sky: cream-mint cloud top, tapering pink-violet rock tiers with cloud puffs, a lit aqua waterfall
    pouring off the front lip into a foam puff far below, and a lollipop, gear or crescent on top (no trees, no grass)."""
    out = [box([15, 1.4, 13], [0, -0.7, 0], "F4E4FC"), box([16, 0.7, 14], [0, -1.7, 0], "B8F2D2"), box([13, 2.4, 11], [0, -3.2, 0], "FFB4D6"), box([10.5, 2.4, 9], [0, -5.6, 0], "E0A8D4"),
           box([8, 2.4, 7], [0, -8.0, 0], "B492E4"), box([5.5, 2.4, 5], [0, -10.4, 0], "E0A8D4"), box([3.0, 2.4, 3], [0, -12.8, 0], "B492E4"),
           box([6, 1.8, 4], [-7.2, -3.4, 2], WHITE), box([5, 1.6, 4], [7.0, -2.6, -2], "F4E6FF"), box([5, 1.6, 4], [-5, -6.4, -3.6], WHITE),
           box([1.4, 0.5, 1.4], [-6.0, 0.15, 5.0], "FFE27A", "Neon", roll=45.0), box([1.4, 0.5, 1.4], [6.4, 0.15, -4.8], "FFE27A", "Neon", roll=45.0)]
    # fall: a sheet down the front (+Z) face from the lip, streaks, foam
    out += [box([5.0, 1.0, 2.0], [0, -0.1, 6.6], "DFFBFF"), box([4.0, 22.0, 0.6], [0, -11.4, 7.1], AQUA, "Neon"), box([0.6, 22.0, 0.7], [-1.2, -11.4, 7.3], "DFFBFF", "Neon"),
            box([0.5, 15.0, 0.7], [1.0, -8.0, 7.3], "DFFBFF", "Neon"), box([0.5, 18.0, 0.7], [1.8, -9.5, 7.3], "DFFBFF", "Neon"),
            box([7.0, 2.2, 4.0], [0, -23.2, 7.5], WHITE), box([5.0, 1.8, 4.2], [-3.4, -22.4, 7.8], "F4E6FF"), box([5.5, 1.8, 3.8], [3.2, -22.6, 7.6], WHITE), box([9.0, 1.4, 4.4], [0, -24.4, 7.4], "EBD8FA")]
    if kind == 0:
        out += turn(lollipop(PINK, CREAM, CORAL), at=(-3, 0, -1), scale=0.9) + turn(lollipop_b(), at=(3.6, 0, 2.2), scale=0.7)
    elif kind == 1:
        out += turn(gear(3.2, 10, 1.4, [GOLD, GOLD2, PINK2]), at=(0, 4.0, -3.5)) + turn(star_column(), at=(-4.6, 0, 1.5)) + turn(star_column(), at=(4.6, 0, 1.5))
    else:
        out += turn(lollipop(VIO2, PINK3, GOLD), at=(2.5, 0, -1), scale=1.0) + turn(sugar_crystal(), at=(-3.6, 0, 1.0), scale=0.9) + turn(cloud_puff(), at=(-3, 0, -3.5), scale=0.9)
    return out


def sky_stairs(n=22):
    """Floating stairs climbing along +X from the ground: cream treads with violet undersides stepping up, a gold rail with lit star lamps every
    fifth post and a lilac stringer; the board's winding stair to the music box. Rise 1.1 a tread, run 2.6."""
    out = []
    for k in range(n):
        x, y = k * 2.6, k * 1.1
        out += [box([2.8, 0.6, 5.2], [x, y + 0.3, 0], (CREAM, CREAM2, PINK3)[k % 3], collide=True), box([2.2, 0.9, 4.0], [x + 0.1, y - 0.45, 0], (VIO3, PINK2)[k % 2])]
        if k % 3 == 0:
            for zz in (-2.4, 2.4):
                out.append(box([0.3, 1.8, 0.3], [x, y + 1.5, zz], GOLD2))
        if k % 5 == 0:
            out.append(box([0.7, 0.7, 0.7], [x, y + 2.8, 2.4], GLOW, "Neon", roll=45.0))
    out += [box([n * 2.6, 0.35, 0.35], [(n - 1) * 1.3, (n - 1) * 0.55 + 2.2, 2.4], GOLD), box([n * 2.6, 0.35, 0.35], [(n - 1) * 1.3, (n - 1) * 0.55 + 2.2, -2.4], GOLD)]
    return out


def candy_ledge(c1=PINK3, c2=PINK2, c3=CREAM):
    """A layered candy shelf that juts from a cliff face: stepped slabs of two pinks with a cream icing top, drips, a gumdrop and a pink lollipop."""
    out = [box([12, 1.6, 5], [0, 0.8, 0], c2), box([13, 0.8, 5.6], [0, 1.9, 0], c3), box([9, 1.4, 4], [0, 2.9, -0.4], c1), box([10, 0.7, 4.6], [0, 3.8, -0.4], c3),
           box([5, 1.4, 3], [-1, 4.8, -0.8], c2), box([5.6, 0.6, 3.5], [-1, 5.6, -0.8], c3)]
    out += [box([0.9, 2.2, 0.6], [x, -0.3, 2.8], c3) for x in (-4.6, -1.5, 2.2, 5.0)] + [box([0.6, 1.2, 0.6], [x, 0.0, 2.9], c3) for x in (-3.0, 0.5, 3.6)]
    out += turn(lollipop(PINK, CREAM, CORAL), at=(3.8, 4.2, 0.2), scale=0.75) + turn(gumdrop(MINT, "28B08A", MINT3), at=(-4.4, 2.7, 1.0), scale=0.6)
    return out


def cloud_mound(c=0):
    """A broad stepped cloud mound for the open middle ground: three white and lilac tiers, a pink shadow band, puff lobes and a lit star tile on top."""
    cols = (("FBEEFD", "F0DDF8", "E6D0F6"), ("FFE4F2", "FFD3EA", "F4C2E0"))[c]
    out = [box([13, 1.8, 10], [0, 0.9, 0], cols[2], collide=True), box([10, 1.8, 8], [0.4, 2.7, 0], cols[1], collide=True), box([7, 1.8, 6], [0.6, 4.5, 0], cols[0], collide=True),
           box([4.5, 1.4, 4], [0.8, 6.1, 0], "FFFFFF"), box([5, 2.2, 5], [-6.2, 0.9, 1.5], cols[1]), box([4, 2.0, 4], [6.0, 0.8, -2], cols[0]), box([3.6, 1.6, 3.6], [-4.4, 2.6, -3.6], cols[0]),
           box([1.2, 0.4, 1.2], [0.8, 6.9, 0], "FFE27A", "Neon", roll=45.0)]
    return out


RECIPES = {
    "MusicTower": {"boxes": music_tower(), "light": {"color": "FFD36B", "range": 40, "brightness": 1.6, "at": [0, 8, 9]}},
    "MusicBox": {"boxes": music_box(), "light": {"color": "FFE08A", "range": 16, "brightness": 1.0, "at": [0, 4, 2]}},
    "GiantGear": {"boxes": gear(7, 14, 1.8, [GOLD, GOLD2, GOLD3])},
    "GiantGearSmall": {"boxes": gear(3.6, 10, 1.4, [GOLD2, GOLD, PINK2])},
    "GiantGearViolet": {"boxes": gear(5.2, 12, 1.6, [VIO2, VIO3, GOLD])},
    "GiantKey": {"boxes": giant_key()},
    "CrescentArch": {"boxes": crescent_arch()},
    "SkyCrescent": {"boxes": sky_crescent()},
    "StairSpiral": {"boxes": stair_spiral()},
    "ToyGate": {"boxes": toy_gate()},
    "ToyBlocks": {"boxes": toy_blocks()},
    "LollipopTree": {"boxes": lollipop(PINK, CREAM, CORAL)},
    "LollipopTreeB": {"boxes": lollipop_b()},
    "LollipopViolet": {"boxes": lollipop(VIO2, PINK3, GOLD)},
    "StarLamp": {"boxes": lamp(), "light": {"color": "FFE9A8", "range": 26, "brightness": 1.5, "at": [0, 7.4, 0]}},
    "CloudPuff": {"boxes": cloud_puff()},
    "CloudBank": {"boxes": cloud_bank()},
    "GumdropRock": {"boxes": gumdrop(CORAL, CORAL2, PINK3)},
    "GumdropRockMint": {"boxes": gumdrop(MINT, "28B08A", MINT3)},
    "GumdropRockLilac": {"boxes": gumdrop(VIO3, VIO2, VIO4)},
    "CandyCaneArch": {"boxes": candy_arch()},
    "RibbonPost": {"boxes": ribbon_post()},
    "MoonSwing": {"boxes": moon_swing(), "light": {"color": "FFE9A8", "range": 16, "brightness": 0.9, "at": [0, 8, 0]}},
    "FloatNote": {"boxes": float_note()},
    "CloudBounce": {"boxes": cloud_bounce()},
    "SkyStar": {"boxes": star(0, 0, 0, 1.3)},
    "IcingDrip": {"boxes": icing(4.5)},
    "IcingLong": {"boxes": icing(6.0)},
    "AquaFall": {"boxes": aqua_fall()},
    "StarTile": {"boxes": star_tile()},
    "StarPost": {"boxes": star_post()},
    "StarColumn": {"boxes": star_column()},
    "CandyTree": {"boxes": pink_tree()},
    "SkyIslet": {"boxes": sky_islet(0)},
    "SkyIsletB": {"boxes": sky_islet(1)},
    "SkyIsletC": {"boxes": sky_islet(2)},
    "MusicTowerHero": {"boxes": music_tower(True), "light": {"color": "FFD36B", "range": 40, "brightness": 1.6, "at": [0, 8, 9]}},
    "PinkStair": {"boxes": stair_spiral(True)},
    "SugarCrystal": {"boxes": sugar_crystal()},
    "DreamIsle": {"boxes": dream_isle(0)},
    "DreamIsleB": {"boxes": dream_isle(1)},
    "DreamIsleC": {"boxes": dream_isle(2)},
    "SkyStairs": {"boxes": sky_stairs()},
    "CandyLedge": {"boxes": candy_ledge()},
    "CandyLedgeB": {"boxes": candy_ledge("D0B4FF", "A07CF0", "F4E6FF")},
    "CloudMound": {"boxes": cloud_mound(0)},
    "CloudMoundB": {"boxes": cloud_mound(1)},
    "RainbowArc": {"boxes": rainbow()},
}

# Ground kinds: saturated and distinct; the tile is only a texture the colour is seen through.
def _k(top, side, body, tile="DreamCloud", material="SmoothPlastic", spawn=True):
    return {"top": tile, "side": tile, "body": tile, "color": top, "sideColor": side, "bodyColor": body, "material": material, "spawn": spawn}


KINDS = {
    "cloudGround": _k("E4BCE6", "DDA8DC", "BC86CE"),
    "candyFall": {"top": "DreamWater", "side": "DreamWater", "body": "DreamWater", "color": "2FB4F0", "sideColor": "2FB4F0", "bodyColor": "2FB4F0", "material": "SmoothPlastic", "spawn": False},
    "cloudBank": _k("FBD3EA", "FF9DB0", "F0809A", spawn=False),
    "cloudPuff": _k("F4E4FC", "DDC4F2", "C4A2E4"),
    "cloudPink": _k("FFD3EA", "FFA6D0", "E070B0"),
    "cloudBed": _k("8C96F0", "6C78DC", "4C52B0", spawn=False),
    "cloudMist": {"top": "DreamWater", "side": "DreamWater", "body": "DreamWater", "color": "B4BCFF", "sideColor": "B4BCFF", "bodyColor": "B4BCFF", "material": "SmoothPlastic", "spawn": False},
    "candyPink": _k("FFB4D6", "FA94AE", "E0708E"),
    "candyRose": _k("FF9CC4", "EE7898", "D8607E"),
    "candyPeach": _k("FFD0B8", "FF9A80", "D0607A"),
    "candyMint": _k("A8F0D8", "4FDDB0", "2CA89A"),
    "candyYellow": _k("FFE890", "F2B43C", "D08A28"),
    "candyViolet": _k("D0B4FF", "A07CF0", "6A44C4"),
    "candyCoral": _k("FBD3EA", "FF9DB0", "F0809A", spawn=False),
    "plazaCream": _k("FFF3DC", "F2DDB8", "D9B878"),
    "grassTop": _k("C4F2D2", "8FE0B8", "9A7AC0", spawn=True),
    "dreamPath": _k("FFF1C8", "F2B43C", "D9953A"),
    "dreamLav": _k("D4C0FF", "B08CF0", "8C66E0", "DreamStone", spawn=False),
    "dreamViolet": _k("7C52DC", "5E3CC0", "4A2EA0", "DreamStone", spawn=False),
    "dreamGold": _k("F2B43C", "DE9A28", "B8741E", "DreamGold", spawn=False),
    "dreamCream": _k("FFF3DC", "F2DDB8", "E0C898", "DreamStone", spawn=False),
    "dreamPink": _k("FF7EB8", "F4559A", "C03A84", "DreamStone", spawn=False),
    "boxGold": _k("F8C24E", "F2B43C", "C88618", "DreamGold"),
    "boxPlum": _k("8A5CE8", "6A42C8", "4A2CA0", "DreamStone"),
    "boxViolet": _k("A07CF4", "8056DC", "5A38B4", "DreamStone"),
    "islandGrass": _k("C4F2D2", "8FE0B8", "9A7AC0"),
    "islandMint": _k("C4F2D2", "8FE0B8", "9A7AC0"),
    "islandPeach": _k("C4F2D2", "8FE0B8", "9A7AC0"),
    "rockBrown": _k("E0B4DC", "D0A0D8", "B492E4", "DreamStone", spawn=False),
    "rockViolet": _k("B89AE6", "A888DE", "9478D0", "DreamStone", spawn=False),
}
