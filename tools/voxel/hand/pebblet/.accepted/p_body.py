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


LILAC = "ACMFGHBDI"
MOSS = "KLNPR"
# lilac tones lifted toward the board's light lilac (the checker: board stone is #a79dc4 with lighter #bdb4d6 blocks, the
# bottom rows stay mid-lilac #6e6585..#7a7096 down to the leg line, never near-black)
HEX = {"A": "#BBAFD0", "C": "#AEA2C6", "M": "#C3B8D6", "F": "#9689AE", "G": "#A397BC", "H": "#877AA0", "B": "#7A7096",
       "D": "#6E6585", "I": "#675D7C"}
MOSS_HEX = {"K": "#8CC63A", "L": "#A8DC3C", "R": "#B4E040", "N": "#7DB32E", "P": "#7DB32E"}
GAIN = (1.27, 1.22, 1.12)  # the renderer's lighting and cube edge lines darken a flat colour by about 20 to 35 percent


def _lift(h):
    return "#%02X%02X%02X" % tuple(min(255, int(int(h[1 + 2 * n:3 + 2 * n], 16) * GAIN[n])) for n in range(3))


PAL = {"body_" + k: _lift(v) for k, v in HEX.items()}
PAL.update({"body_" + k: v for k, v in MOSS_HEX.items() if k != "P"})
SHADE = {"M": "A", "A": "C", "C": "G", "G": "F", "F": "H", "H": "B", "B": "D", "D": "I", "I": "I"}
TILE = {"body_tile": "#F0D4A8", "body_tile_lo": "#D9B98C", "body_spiral": "#5B4A68"}
PAL.update(TILE)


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
        if cand:
            ch = cand[0]
        else:  # interior or top/bottom: the front map's tone at this column, else the row's middle
            ch = at("front", min(max(i - OX, 0), 26), r) or "A"
        if ch in MOSS:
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
