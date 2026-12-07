"""body: the big lilac boulder, rows 9..26. Colours come from the board cell maps (lilac cells only; moss, face and stone
cells take the nearest lilac cell of the row, the other parts paint over them)."""
from .shared import *

# board colour maps, rows 9..26 (index 0 = row 9), one letter per block (hex in measure.py legend)
MAPS = {
 "front": [
  ".....LEEEEQNKKDBBDBQN......",
  "....KNKNNLLRKKKNBBBNKKL....",
  "...NPLRLRRLLNQMMMMMMMGN....",
  "..NQKLLPKKNDCMMJMACAACAC...",
  "...GNLNDBFFMMMAAHGJJJJGG...",
  ".EFGLPPMAAAAAMAFDJCOOJACC..",
  ".EFQKDCMMMMMMMCBJJPJPOJCGG.",
  ".FKNKFMMMMIGMACHJAPOOPJFGM.",
  "NNNDDCMMOOOOOACFJJLOOKJHGG.",
  "KKPBFACMFMMACAAGBJJRLJJHFH.",
  "KPIBFCGJJAAAAMMAHIJJJJDFMFH",
  "PIEJFGJEJJCCOOOOOOIIIDEJEJF",
  "NDHEBFEEEEGCOEEEEOFFFHEEEEH",
  ".GEENFHDHFCCCQEEEGCGCFDEEBB",
  "..EENIBHHCGACBEEEFGGGGFDHH.",
  "...DDBIIIBHHGHBDBFFCBIIII..",
  "....IOIDIIODHBBBBBBIIIO....",
  "......BBBBIOOIIIOOIDBB.....",
 ],
 "right": [
  ".....LLDBBBFFFFQQQEEE.....",
  "....NNKKLLKKKKLLLKKNKN....",
  "....NAQNRRRRRRLKRRRKKKL...",
  "...CCCAHNRRRLNNPPLNNPKLR..",
  "....HCAAFKKKPBAMGNDFHBNL..",
  "..O..FAAGDKRHCAACGCAMAFPL.",
  ".QP..BCACFPRHCAAACAAACFPK.",
  ".OO.JDCACFPLFCFAAAACCGGGGK",
  ".KK.MFCCALKKFGFAAAAGFFFGGN",
  "....DFCCGDPDGGHBHBHFGMACCP",
  "...ICGGCFHGMMMMMFFFHCAACCG",
  ".DIEEJGCFBAAAAAAAHFCFCCGGG",
  ".EDEEJECFDAACAAAADBAQCCFGF",
  ".EDHEQDCKDAAAABCAHHCPIHGGH",
  ".QBHBDBBDBBBHFHDDHFBIDBFH.",
  "...DBIHBBFDBBFHIIFGDIIII..",
  "......IIIBHHBBDDBBIIIID...",
  "......DDIOOIIIIIIOIIID....",
 ],
 "back": [
  ".....NNNQQKKQHHHQNQNNK.....",
  "....KLNLRRLLKKKKKLRRKKK....",
  "....KKPLLNPLRRRLNNLRPNPL...",
  "....NDGNNGBPPRPPPGDKQCPN...",
  "...NNGCFBMCHPRDHAMGBHCGPN..",
  "..QQCGGCAMAAGLFAMMAACCCGGL.",
  ".ENHFFGCAAACGHCAAMAAACGHHK.",
  ".GFCAMMCCGJJJJJJJGAAAMGCFN.",
  ".BCACCAAGGJGGGFFJJCAAACCBKK",
  "LDGGGGAAAAJGJJJGJJCAMMAADKK",
  "NFGGFMAAACJGJGJGJJCAAMGCCNK",
  "PFCGFAAGACJGFFFGJJCCAAFCCBN",
  "PHFGFAGFAFJJJJJJJHAFGAGCFDN",
  "NHHHHGHBCGHBBDDBBHCBHFGFFB.",
  "..DBDBBBBBHBBBBBHBDBBBDDD..",
  "...DBHBFBBFHHFHHHHHHBHDD...",
  "....IIIIDBDDDDDDDDIIIII....",
  ".....DDIIIOOIIIOOOIIDD.....",
 ],
 "left": [
  "......EEQQHGGHEEEEEEKK.....",
  ".....KPNKLLKKPNNNNKKLNK....",
  "....LNKRRKKLRRRRRRRKRLN....",
  "...LNPNLLPQLLPLRRRKPLLCC...",
  "..KLPBHBDAABDPLLLKQGQQCCB..",
  "..PHCAACAAMAFBPKRPHAAMMAD..",
  ".KPHGCAAAMMAAABDRNCMAMMAD..",
  ".NKFFFGAAAACCGFQLHGAAAFAIJ.",
  ".PGFFHCAAACLLLLLPFAAAOOIB..",
  ".FGCMMCCCCFNLKPDPBAAAAACAD.",
  "NFFGAAGCCGFDLLFFAQCCCAAGCI.",
  "PFFGCCFAAMMFBBHCMFGCJJEOOQ.",
  "BFFFCHFAAAMACCHAMFAGEEEHQE.",
  ".HFFDDGAAAAAAAHAAHGDQEHGQE.",
  ".DHBBDBGFBCAHHHBBBHBDBHFIQ.",
  "..DBIDBDFGAABFFBBFHHBDIB...",
  "....IDIIBBHDIIDHHBIIDDI....",
  ".....IIIIOIIIIIIOOIII......",
 ],
}

OVR = {
 "front": {(9, 7): '#DCA064', (9, 8): '#F0B478', (9, 9): '#DCA064', (9, 10): '#A0783C', (11, 13): '#78783C', (12, 15): '#F0DCF0', (14, 2): '#8C78A0', (15, 2): '#8C788C', (15, 3): '#8C8C50', (16, 1): '#8C788C', (19, 2): '#50503C', (20, 1): '#50643C', (20, 4): '#8C78A0', (21, 1): '#646464', (21, 2): '#8C7878', (21, 4): '#786478', (21, 6): '#DCA078', (22, 4): '#78A028', (23, 4): '#78B400', (23, 16): '#F0788C', (25, 10): '#282828', (25, 22): '#282828', (26, 11): '#141428', (26, 16): '#28283C', (26, 17): '#28283C'},
 "right": {(9, 15): '#8C7850', (9, 16): '#B48C50', (9, 17): '#C88C50', (9, 18): '#DCA064', (15, 5): '#645078', (16, 5): '#505064', (16, 9): '#8C788C', (18, 21): '#C8B4C8', (19, 5): '#A08CA0', (20, 6): '#B4A08C', (21, 20): '#788C64', (22, 5): '#B47850', (22, 6): '#645064', (22, 8): '#8CA014', (22, 9): '#647850', (22, 10): '#B4A0C8', (22, 20): '#787828', (22, 21): '#503C50', (23, 5): '#505064', (23, 8): '#786450', (23, 23): '#8C78A0', (24, 6): '#786478', (24, 20): '#503C50', (24, 23): '#503C50', (14, 21): '#B4A0C8'},
 "back": {(9, 8): '#8C7850', (9, 9): '#A08C28', (9, 16): '#8C8C28', (9, 18): '#787850', (14, 2): '#78A050', (14, 3): '#8C8C78', (16, 10): '#F0DCB4', (21, 10): '#F0DCB4', (22, 0): '#508C00'},
 "left": {(9, 8): '#B48C50', (9, 9): '#78643C', (12, 10): '#78783C', (13, 18): '#8C7828', (13, 22): '#B4A0B4', (14, 19): '#B4A0C8', (15, 19): '#B4B4C8', (15, 21): '#C8B4C8', (16, 15): '#787850', (16, 17): '#8C7878', (17, 11): '#A0C814', (17, 12): '#A0C800', (17, 13): '#A0C800', (17, 14): '#A0C800', (17, 15): '#A0C800', (17, 21): '#140014', (18, 11): '#78A000', (18, 12): '#A0C800', (18, 13): '#8CC800', (18, 14): '#647814', (18, 16): '#506428', (18, 21): '#B4A0B4', (19, 12): '#8CC800', (19, 13): '#8CC800', (19, 19): '#B4A0B4', (20, 19): '#B4A0A0', (21, 3): '#8C78A0', (21, 19): '#B4A078', (22, 17): '#787878', (22, 19): '#645064', (22, 20): '#B47850', (23, 19): '#646478', (23, 21): '#645078', (26, 19): '#503C50', (26, 20): '#503C50', (15, 20): '#B4A0B4'},
}

LILAC = "ACMFGHBDI"
MOSS = "KLNPR"
# lilac tones lifted toward the board's light lilac (the checker: board stone is #a79dc4 with lighter #bdb4d6 blocks, the
# bottom rows stay mid-lilac #6e6585..#7a7096 down to the leg line, never near-black)
HEX = {"A": "#BBAFD0", "C": "#AEA2C6", "M": "#C3B8D6", "F": "#9689AE", "G": "#A397BC", "H": "#877AA0", "B": "#7A7096",
       "D": "#5A5070", "I": "#3A3248"}
MOSS_HEX = {"K": "#8CC63A", "L": "#A8DC3C", "R": "#B4E040", "N": "#7DB32E", "P": "#7DB32E"}
GAIN = (1.0, 1.0, 1.0)  # the renderer's lighting and cube edge lines darken a flat colour by about 20 to 35 percent


def _lift(h):
    return "#%02X%02X%02X" % tuple(min(255, int(int(h[1 + 2 * n:3 + 2 * n], 16) * GAIN[n])) for n in range(3))


PAL = {"body_" + k: _lift(v) for k, v in HEX.items()}
PAL.update({"body_" + k: v for k, v in MOSS_HEX.items() if k != "P"})
SHADE = {"M": "A", "A": "C", "C": "G", "G": "F", "F": "H", "H": "B", "B": "D", "D": "I", "I": "I"}
TILE = {"body_tile": "#F2C59D", "body_tile_lo": "#D9B98C", "body_spiral": "#E8B892"}
PAL.update(TILE)
PAL.update({"body_" + h: h for d in OVR.values() for h in d.values()})


def _lum(ch):
    h = HEX[ch]
    return int(h[1:3], 16) * 0.3 + int(h[3:5], 16) * 0.59 + int(h[5:7], 16) * 0.11


def _fill(row):
    """cells that are not lilac (moss, face, stones, emblem, tile: other parts paint them) get the lilac tone nearest to the mean of the lilac
    cells within 4 blocks in the same row, so the patch under another part stays calm"""
    idx = [c for c, ch in enumerate(row) if ch in LILAC]
    if not idx:
        return None
    out = []
    for c, ch in enumerate(row):
        if ch in LILAC:
            out.append(ch)
            continue
        near = [q for q in idx if abs(q - c) <= 4] or [min(idx, key=lambda q: abs(q - c))]
        mean = sum(_lum(row[q]) for q in near) / len(near)
        out.append(min(LILAC, key=lambda t: abs(_lum(t) - mean)))
    return out


def _view(name):
    rows = [_fill(row) for row in MAPS[name]]
    if name == "front":  # solid left-edge moss band, 2 wide from row 14, 3 wide from row 17, down to row 21
        for r in range(14, 22):
            row, src = rows[r - 9], MAPS["front"][r - 9]
            first = min(c for c, ch in enumerate(src) if ch != ".")
            for c in range(first, first + (3 if r >= 17 else 2)):
                row[c] = "K" if (r + c) % 3 else "L"
    return rows


def _plates(name):
    """connected runs of the lightest tones (A, M) in the right and left maps: the raised stone slabs"""
    M = MAPS[name]
    seen, out = set(), []
    for r, row in enumerate(M):
        for c, ch in enumerate(row):
            if ch in "AM" and (r, c) not in seen:
                st, comp = [(r, c)], []
                seen.add((r, c))
                while st:
                    a, b = st.pop()
                    comp.append((a, b))
                    for da, db in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        x, y = a + da, b + db
                        if 0 <= x < len(M) and 0 <= y < len(M[x]) and M[x][y] in "AM" and (x, y) not in seen:
                            seen.add((x, y))
                            st.append((x, y))
                cs = [p[1] for p in comp]
                if len(comp) >= 12 and max(cs) - min(cs) >= 3:
                    out.append(set((p[0] + 9, p[1]) for p in comp))
    return out


# tile on the front-left flank: board front cols 2..4, rows 20..23 (3 wide, 4 tall), cream with a dark spiral
TILE_ROWS = ["DDD", "D.D", "DD.", "..."]


def build(g):
    g.begin("body")
    vm = {n: _view(n) for n in MAPS}
    cube = {}
    for r in range(9, 27):
        f, b = FRONT[r], RIGHT[r]
        m = layer(g, r, f[0], f[1], max(b[0], FACE_Y0[r]), b[1], p=3.0 if 12 <= r <= 22 else 3.6)
        for i, j, k in cells(g, m):
            cube[(i, j, k)] = r

    def exposure():
        front, back, right, left = {}, {}, {}, {}
        for (i, j, k) in cube:
            front[(i, k)] = min(front.get((i, k), 99), j)
            back[(i, k)] = max(back.get((i, k), -1), j)
            right[(j, k)] = max(right.get((j, k), -1), i)
            left[(j, k)] = min(left.get((j, k), 99), i)
        return front, back, right, left

    front, back, right, left = exposure()
    # relief: the slabs stand proud because the stone one block around them is cut back by one cube
    shaded = set()
    for name, ext in (("right", right), ("left", left)):
        for plate in _plates(name):
            ring = set()
            for (r, c) in plate:
                for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    q = (r + dr, c + dc)
                    if q not in plate:
                        ring.add(q)
            for (r, c) in ring:
                if not 9 <= r <= 26 or r < 12 or r > 24:
                    continue
                j = OY + c if name == "right" else OY + 26 - c
                k = K(r)
                i = ext.get((j, k))
                ch = vm[name][r - 9][c] if 0 <= c < len(vm[name][r - 9]) else None
                if i is None or ch not in LILAC or (i, j, k) not in cube:
                    continue
                del cube[(i, j, k)]
                ni = i - 1 if name == "right" else i + 1
                if (ni, j, k) in cube:
                    shaded.add((ni, j, k))
    front, back, right, left = exposure()

    def at(name, c, r):
        if (r, c) in OVR.get(name, {}):
            return OVR[name][(r, c)]
        row = vm[name][r - 9]
        if row is None or c < 0 or c >= len(row):
            return None
        return row[c]

    for (i, j, k), r in cube.items():
        cand = []
        if front[(i, k)] == j:
            cand.append(at("front", i - OX, r))
        if back[(i, k)] == j:
            cand.append(at("back", OX + 26 - i, r))
        if right[(j, k)] == i:
            cand.append(at("right", j - OY, r))
        if left[(j, k)] == i:
            cand.append(at("left", OY + 26 - j, r))
        cand = [c for c in cand if c]
        cand.sort(key=lambda c: c[0] != "#")
        if cand:
            ch = cand[0]
        else:  # interior or top/bottom: the front map's tone at this column, else the row's middle
            ch = at("front", min(max(i - OX, 0), 26), r) or "A"
        if ch[0] == "#":
            pass
        elif ch in MOSS:
            ch = "N" if ch == "P" else ch
        elif (i, j, k) in shaded:
            ch = SHADE[ch]
        g.cubes([(i, j, k)], "body_" + ch)
    # spiral tile, one cube proud of the front-left flank, flat per row at that row's outermost cube
    for dr, line in enumerate(TILE_ROWS):
        r = 20 + dr
        for dc, s in enumerate(line):
            i = OX + 2 + dc
            js = [j for (ii, j, kk) in cube if ii == i and kk == K(r)]
            if not js:
                continue
            j0 = min(js)
            colour = "body_spiral" if s == "D" else ("body_tile_lo" if dr == 3 else "body_tile")
            g.cubes([(i, j0 - 1, K(r))], colour)
