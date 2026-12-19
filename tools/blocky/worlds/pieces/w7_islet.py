"""Eclipse's floating void islands, after the centre island of the 'AFTER' picture of 07_The_Eclipse.jpg: a mossy green top with lime tufts, a warm
tan soil band, purple-grey rock stepping down to jagged points, pink crystal drips hanging below, pink crystals and a void-root crystal growth on top (ivory stone, no foliage)."""
from shape import box, turn

GR = ["B8AEC4", "D8CCE0", "E8DEE8"]       # ivory ruin-stone tops (START_HERE: no conventional foliage in The Eclipse)
SOIL = ["C88A5A", "A86A4C", "E0A868"]     # tan band
RK = ["8E7CB0", "6E5E94", "50427A", "3C3160"]  # purple-grey rock, light to dark
CR, CR2, CR3 = "C45CF0", "E890FF", "F8C8FF"
TRUNK = "2A1E3C"   # void root
PINK = ["7A4AB8", "A070E0", "C8A0FF"]   # violet crystal growth, not blossom
CYAN = "8CE8FF"
SL = "Slate"


def body():
    out = [box([13, 1.0, 10.4], [0, -0.5, 0], GR[0], "Slate", collide=True), box([11.6, 0.5, 9.2], [0.2, 0.15, -0.2], GR[1], "Slate", collide=True)]
    # lime tufts and a fringe of green over the soil
    for x, z, w in ((-5.2, 3.4, 1.6), (4.6, 3.8, 1.4), (-1.6, 4.6, 1.2), (5.6, -2.6, 1.2), (-5.8, -1.4, 1.2), (2.4, -4.4, 1.4)):
        out.append(box([w, 0.7, w], [x, 0.3, z], GR[2], "Slate"))
    out += [box([13.4, 0.8, 3.0], [0, -1.4, 3.8], GR[1], "Slate"), box([3.2, 0.8, 10.6], [-5.2, -1.4, 0], GR[0], "Slate"), box([3.0, 0.8, 8.4], [5.4, -1.4, -0.4], GR[1], "Slate")]
    # soil band, broken blocks
    out += [box([12.4, 1.6, 9.4], [0, -2.0, 0], SOIL[1], SL, collide=True), box([3.2, 1.6, 2.2], [-4.6, -2.0, 4.8], SOIL[0], SL), box([2.6, 1.4, 2.2], [3.4, -2.0, 4.8], SOIL[2], SL),
            box([2.2, 1.6, 2.6], [6.4, -2.2, 1.2], SOIL[0], SL), box([2.4, 1.4, 2.4], [-6.4, -2.0, -1.8], SOIL[2], SL), box([2.8, 1.2, 2.0], [1.0, -2.2, -5.0], SOIL[0], SL)]
    # rock, stepping in
    out += [box([11, 2.6, 8.4], [-0.2, -4.1, 0], RK[1], SL, collide=True), box([2.6, 2.2, 2.4], [5.8, -4.0, 3.4], RK[0], SL), box([2.8, 2.4, 2.2], [-5.8, -4.1, -2.8], RK[2], SL),
            box([10.0, 2.8, 7.8], [0.2, -6.6, 0.2], RK[2], SL, collide=True), box([2.4, 2.6, 2.4], [-4.4, -6.2, 2.6], RK[1], SL), box([2.2, 2.4, 2.4], [4.6, -6.4, -2.4], RK[0], SL),
            box([7.6, 2.8, 6.0], [-0.2, -9.2, 0.3], RK[2], SL), box([2.2, 2.0, 2.2], [3.0, -9.0, 2.0], RK[1], SL), box([2.4, 2.2, 2.0], [-3.2, -9.2, -1.6], RK[3], SL),
            box([5.0, 2.4, 4.0], [0.2, -11.6, 0], RK[3], SL), box([2.0, 2.4, 2.0], [-1.4, -12.2, 0.8], RK[2], SL), box([1.8, 2.6, 1.8], [1.8, -12.0, -0.6], RK[3], SL)]
    # pink crystal drips under the rock
    out += [box([1.6, 3.6, 1.6], [-4.2, -9.8, 1.4], CR, neon=True), box([1.0, 2.2, 1.0], [-4.2, -12.6, 1.4], CR2, neon=True),
            box([1.4, 3.0, 1.4], [3.6, -9.6, -1.2], CR, neon=True), box([0.8, 2.0, 0.8], [3.6, -12.0, -1.2], CR3, neon=True),
            box([1.0, 2.4, 1.0], [-1.6, -13.6, 1.0], CR2, neon=True)]
    # roots clinging to the cliff
    out += [box([0.7, 4.0, 0.7], [6.0, -5.6, -1.0], TRUNK, SL), box([0.5, 2.6, 0.5], [-6.4, -5.2, 2.0], TRUNK, SL), box([0.5, 2.2, 0.5], [2.0, -6.0, 4.0], TRUNK, SL)]
    return out


def crystal(h, w, at, lean=0.0):
    x, y, z = at
    return [box([w * 1.2, h * 0.34, w * 1.2], [x, y + h * 0.17, z], CR, neon=True), box([w * 0.9, h * 0.34, w * 0.9], [x + lean * 0.2, y + h * 0.5, z], CR2),
            box([w * 0.62, h * 0.2, w * 0.62], [x + lean * 0.4, y + h * 0.77, z], CR2), box([w * 0.32, h * 0.14, w * 0.32], [x + lean * 0.6, y + h * 0.94, z], CR3)]


def tree(x, z, s=1.0):
    out = [box([1.0 * s, 2.6 * s, 1.0 * s], [x, 1.3 * s, z], TRUNK, SL), box([0.7 * s, 1.8 * s, 0.7 * s], [x + 0.5 * s, 3.4 * s, z], TRUNK, SL)]
    for dx, dy, dz, w, c in ((0, 4.6, 0, 3.4, 0), (-2.0, 3.9, 0.4, 2.2, 1), (2.1, 4.1, -0.4, 2.4, 1), (0.4, 5.9, 0.2, 2.2, 2), (-0.6, 4.6, 1.8, 1.6, 2), (1.4, 4.6, 1.8, 1.4, 1)):
        out.append(box([w * s, w * 0.7 * s, w * s], [x + dx * s, dy * s, z + dz * s], PINK[c]))
    return out


def falls(x, z, h):
    return [box([1.6, h, 0.6], [x, -h / 2 - 1.0, z], CYAN, neon=True), box([0.5, h, 0.7], [x, -h / 2 - 1.0, z], "FFFFFF", neon=True)]


def void_islet(kind=0):
    out = body()
    if kind == 0:   # crystal cluster and a blossom tree
        out += crystal(5.6, 1.4, (-1.2, 0.4, -1.6)) + crystal(4.2, 1.1, (0.8, 0.4, -1.2), 0.6) + crystal(3.0, 0.9, (-2.6, 0.4, -0.6), -0.5) + tree(4.0, 1.6, 1.0)
    elif kind == 1:  # falls and two small trees
        out += falls(2.4, 5.4, 16.0) + tree(-3.8, 1.0, 1.0) + tree(1.8, -2.4, 0.8) + crystal(3.4, 1.0, (4.8, 0.4, 2.8))
    else:  # a big crystal cluster
        out += crystal(8.2, 1.9, (0, 0.4, 0)) + crystal(5.4, 1.4, (-2.8, 0.4, 0.8), -0.6) + crystal(6.0, 1.4, (2.6, 0.4, -0.6), 0.6) + crystal(3.2, 1.0, (-1.0, 0.4, 3.0)) + crystal(3.0, 1.0, (4.4, 0.4, 2.6), 0.4)
    return out


def void_root():
    out = [box([3.4, 1.2, 3.4], [0, 0.6, 0], RK[3], SL, collide=True), box([2.4, 3.0, 2.4], [0, 2.4, 0], RK[2], SL, collide=True), box([1.8, 3.0, 1.8], [0.5, 5.2, 0], RK[3], SL),
           box([1.4, 2.6, 1.4], [1.1, 7.6, 0], RK[2], SL), box([0.9, 1.6, 0.9], [1.5, 9.4, 0], RK[3], SL), box([0.6, 1.0, 0.6], [1.7, 10.5, 0], PINK[1], neon=True)]
    out += [box([0.25, 2.8, 0.25], [0.1, 2.4, 1.25], CR, neon=True), box([0.25, 2.2, 0.25], [0.55, 5.2, 0.95], CR2, neon=True),
            box([4.2, 1.2, 1.4], [-2.6, 3.4, 0], RK[3], SL, roll=24.0), box([3.4, 1.0, 1.2], [-4.9, 1.6, 0], RK[2], SL, roll=40.0), box([0.6, 0.5, 0.5], [-5.9, 0.7, 0], PINK[1], neon=True),
            box([1.4, 4.2, 1.4], [-0.4, 3.3, -2.2], RK[2], SL), box([1.1, 3.2, 1.1], [0.2, 5.6, -2.5], RK[3], SL), box([0.5, 0.8, 0.5], [0.6, 7.5, -2.5], CR, neon=True),
            box([3.6, 1.1, 1.3], [2.4, 2.4, 1.6], RK[3], SL, roll=-20.0), box([0.5, 0.5, 0.5], [4.1, 1.8, 1.6], PINK[1], neon=True)]
    return out


RECIPES = {"VoidIslet": {"boxes": void_islet(0)}, "VoidIsletB": {"boxes": void_islet(1)}, "VoidIsletC": {"boxes": void_islet(2)}}
