"""Emberfall's Ruins of Pyra gate, after the board's top-left ruin arch: a tall freestanding portal, two chunky layered piers (warm brown-violet courses,
orange-gold glyph blocks with lit runes, yellow-topped bands, crenellated tops), a stepped stack on each outer side, a high thick cracked lintel with an
orange-red keystone glow, and a small stepped shrine under the arch. Opening about 30 tall by 12.5 wide."""
from shape import box

G0, G1, G2, G3, G4 = "F8D868", "F4BC48", "EBA032", "BC7E24", "8E5E22"   # yellow top, light gold, orange-gold, ochre, dark
S1, S2, S3 = "7A6070", "624C66", "483A52"                               # warm brown-violet
BL = "7A7088"
RU, RU2, KEY, DK = "FFD23A", "FF8C34", "FF5A2A", "2A2430"


def pier(x, s):
    o = [box([8.4, 1.6, 8.2], [x, 0.8, 0], S2, "Slate", collide=True), box([7.4, 0.8, 7.2], [x, 2.0, 0], G3, "Slate"),
         box([6.4, 7.0, 6.4], [x, 5.9, 0], S1, "Slate", collide=True), box([1.4, 5.0, 0.4], [x - 1.8, 5.9, 3.3], S3, "Slate"), box([1.4, 5.0, 0.4], [x + 1.8, 5.9, 3.3], G2, "Slate"),
         box([7.2, 0.9, 7.0], [x, 9.85, 0], G0, "Slate"),
         box([6.4, 5.6, 6.4], [x, 13.1, 0], G2, "Slate", collide=True), box([4.4, 3.6, 0.4], [x, 13.1, 3.3], BL, "Slate"), box([1.4, 2.4, 0.3], [x, 13.1, 3.6], RU, neon=True), box([2.6, 0.5, 0.3], [x, 13.6, 3.6], RU2, neon=True),
         box([7.2, 0.9, 7.0], [x, 16.35, 0], G0, "Slate"),
         box([6.4, 6.0, 6.4], [x, 19.8, 0], S2, "Slate", collide=True), box([1.4, 4.0, 0.4], [x - 1.8, 19.8, 3.3], G3, "Slate"), box([1.4, 4.0, 0.4], [x + 1.8, 19.8, 3.3], S3, "Slate"),
         box([7.2, 0.9, 7.0], [x, 23.25, 0], G0, "Slate"),
         box([6.4, 5.0, 6.4], [x, 26.2, 0], G2, "Slate", collide=True), box([4.0, 3.0, 0.4], [x, 26.2, 3.3], BL, "Slate"), box([1.2, 2.0, 0.3], [x, 26.2, 3.6], RU, neon=True),
         box([7.2, 0.9, 7.0], [x, 29.15, 0], G0, "Slate")]
    return o


def stack(sign):
    x = 17.0 * sign
    return [box([6.4, 2.0, 6.0], [x, 1.0, 0], S2, "Slate", collide=True), box([5.2, 4.4, 5.0], [x, 4.2, 0], G2, "Slate", collide=True), box([5.6, 0.8, 5.4], [x, 6.8, 0], G0, "Slate"),
            box([4.2, 4.0, 4.0], [x, 9.2, 0], S1, "Slate", collide=True), box([2.6, 3.0, 2.8], [x + 0.4 * sign, 12.7, 0], G1, "Slate"), box([2.4, 2.2, 0.3], [x, 4.2, 2.6], BL, "Slate"), box([0.8, 1.2, 0.3], [x, 4.2, 2.8], RU, neon=True)]


def ruin_gate():
    out = pier(-9.5, -1) + pier(9.5, 1) + stack(-1) + stack(1)
    out += [box([14.0, 5.0, 6.8], [-7.2, 32.9, 0], S2, "Slate", collide=True), box([13.0, 4.6, 6.6], [7.8, 32.6, 0], S1, "Slate", collide=True),
            box([14.8, 1.0, 7.4], [-7.0, 35.9, 0], G0, "Slate"), box([13.8, 0.9, 7.2], [7.6, 35.7, 0], G1, "Slate"), box([29, 0.8, 7.0], [0.4, 30.0, 0], G3, "Slate"),
            box([2.8, 2.0, 0.3], [-6.4, 32.9, 3.5], RU, neon=True), box([2.8, 2.0, 0.3], [7.0, 32.8, 3.5], RU, neon=True), box([1.2, 4.0, 2.4], [0.7, 32.9, 0.5], DK),
            box([2.6, 2.6, 0.5], [-1.6, 32.9, 3.5], KEY, neon=True), box([2.0, 1.6, 2.0], [-9.6, 37.0, 0.3], G1, "Slate"), box([2.4, 1.4, 2.4], [6.0, 36.8, 0], G2, "Slate"), box([6.0, 0.5, 2.4], [-5.0, 36.5, 0], RU2, neon=True),
            box([4.8, 1.2, 4.8], [0, 0.6, 0], G3, "Slate", collide=True), box([3.6, 5.8, 3.6], [0, 4.1, 0], S1, "Slate", collide=True), box([4.2, 0.8, 4.2], [0, 7.4, 0], G0, "Slate"),
            box([3.2, 3.2, 3.2], [0, 9.4, 0], G2, "Slate"), box([2.2, 1.0, 2.2], [0, 11.5, 0], G1, "Slate"), box([1.4, 1.2, 1.4], [0, 12.6, 0], KEY, neon=True),
            box([1.6, 1.0, 0.3], [0, 4.0, 1.9], RU2, neon=True),
            box([1.8, 1.0, 1.6], [-3.6, 0.5, 3.8], S3, "Slate"), box([1.4, 0.8, 1.4], [3.4, 0.4, 4.4], G4, "Slate")]
    return out


RECIPES = {"RuinGate": {"boxes": ruin_gate()}}
