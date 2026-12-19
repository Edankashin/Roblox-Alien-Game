"""Dreamdrift terrain tints (round 17). Board 06_Dreamdrift.jpg, median of the front cloud sea: 229,185,242 (pink-lilac) with shade 171,138,217 and
204,176,250; its pink cliffs 227,136,215. The DreamCloud tile has no art (id 0), so Studio shows the colour itself, lit and a little brighter than the
tint: the old floor (E4BCE6 and FFD3EA) read near white, so every cloud kind is pulled down toward the board's mid cloud and its shade, with deeper
sides and bodies so the edges of the blocks read as shaded puffs. cloudShade is the board's violet shade, painted in patches for relief."""
RECIPES = {}


def _k(top, side, body, tile="DreamCloud", material="SmoothPlastic", spawn=True):
    return {"top": tile, "side": tile, "body": tile, "color": top, "sideColor": side, "bodyColor": body, "material": material, "spawn": spawn}


KINDS = {
    "cloudGround": _k("CC9CE2", "B684D2", "8A5EB8"),
    "cloudShade": _k("B48CDC", "9C74C8", "7A52AC"),
    "cloudPink": _k("F2A2D0", "E082BA", "BC5C98"),
    "cloudPuff": _k("E8CAF6", "CDAAE8", "A888D0"),
    "cloudBed": _k("7480E4", "5A66CC", "3C42A0", spawn=False),
    "cloudBank": _k("EBB8E0", "E08CB4", "C06A98", spawn=False),
    "dreamPath": _k("FFE4A0", "F2B43C", "D9953A"),
}
