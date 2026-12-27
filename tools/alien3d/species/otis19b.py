"""Otis, after the approved source (media/alien-production-v4/aliens/Otis/approved_source.png). The accepted identity and its
mechanical details are kept: a purple octopus in a cracked glass dome with a cream and orange frame, a yellow top light, a
chest plate with cyan bars, eight purple tentacle legs with orange joint rings and cyan strips, a blue side plate with a yellow
star, a reactor backpack with three cyan cells, and a dish antenna (the animated part `antenna`). Built from large chamfered
volumes; the back carries the reactor so the rear view is as rich as the front."""
import math
from core import Spec, deg, axis_angle, mat_mul, mat_vec, euler

CREAM, CREAMD, ORANGE, ORANGED = "F2E3C6", "D8C4A0", "F08A24", "C96A14"
METAL, DARK = "8A8798", "3B3A4C"
PURPLE, ACCENT, DEEP = "8A3FE0", "B07CF5", "6A2FC0"
CYAN, YELLOW, GLASS, BLUE = "47E6F2", "FFD84A", "BFD0FF", "2F6FD6"


def build():
    s = Spec("Otis", scale=0.86)
    B = s.block
    # chassis: a dark metal core, a cream collar, orange armour at the four diagonals
    B("Core", (0, 0, 1.12), (1.9, 1.9, .62), DARK, .22)
    B("Collar", (0, 0, 1.5), (2.3, 2.3, .4), CREAM, .16)
    B("Skirt", (0, 0, .86), (1.5, 1.5, .3), METAL, .12)
    for a in (45, 135, 225, 315):
        r = math.radians(a)
        B("Armour", (math.sin(r) * 1.06, math.cos(r) * 1.06, 1.36), (.74, .42, .56), ORANGE, .12, deg(0, 0, -a))
    # chest plate with two cyan bars
    B("Chest", (0, -1.2, 1.22), (.98, .3, .66), CREAM, .1)
    B("ChestInset", (0, -1.36, 1.22), (.72, .06, .42), DARK, .02, shadow=False)
    for z in (1.31, 1.13):
        B("ChestBar", (0, -1.39, z), (.56, .05, .1), CYAN, 0, glow=True, shadow=False)
    # eight tentacle legs: an orange joint ring at the hip, an upper reach, a knee ring, a lower leg with a cyan strip, a toe
    for k in range(8):
        a = math.radians(22.5 + 45 * k)
        dx, dy = math.sin(a), math.cos(a)
        yaw = euler(0, 0, -a)
        def leg(name, r, z, dims, col, bevel, tilt=0.0, glow=False, shadow=True):
            rot = mat_mul(yaw, axis_angle((1, 0, 0), math.radians(tilt)))
            B(name, (dx * r, dy * r, z), dims, col, bevel, rot, glow=glow, shadow=shadow)
        leg("Hip", 1.12, .98, (.5, .46, .5), ORANGE, .12)
        leg("Thigh", 1.42, .98, (.38, .62, .38), PURPLE, .11, -18)
        leg("Knee", 1.72, .86, (.46, .4, .46), ORANGED, .11)
        leg("Shin", 1.84, .46, (.4, .42, .78), PURPLE, .12, 10)
        leg("Strip", 2.04, .5, (.14, .06, .44), CYAN, 0, 10, glow=True, shadow=False)
        leg("Toe", 2.02, .12, (.44, .6, .24), DEEP, .08, -20)
        leg("ToeTip", 2.3, .3, (.34, .3, .22), ACCENT, .08, -40)
    # helmet: glass dome, cream base ring, an arch over the top, orange ear bolts, the yellow light
    B("Ring", (0, 0, 1.78), (2.12, 2.12, .26), CREAM, .1)
    B("Dome", (0, 0, 2.5), (1.86, 1.86, 1.46), GLASS, .62, alpha=.78)
    for j in (-1, 1):
        B("FrameDiag", (j * .78, 0, 3.08), (.62, .4, .24), CREAM, .09, deg(0, j * 45, 0))
        B("FrameDiagLow", (j * .98, 0, 1.98), (.3, .4, .34), ORANGE, .1)
        B("FrameSeg", (j * .5, 0, 3.32), (.3, .42, .2), ORANGE, .07)
    B("ArchTop", (0, 0, 3.3), (1.1, .36, .22), CREAM, .09)
    for j in (-1, 1):
        B("ArchPost", (j * 1.02, 0, 2.5), (.22, .36, .9), CREAM, .08)
        B("EarBolt", (j * 1.16, 0, 2.5), (.3, .56, .56), ORANGE, .12)
        B("EarCap", (j * 1.33, 0, 2.5), (.1, .3, .3), DARK, .04, shadow=False)
    B("LightBase", (0, 0, 3.48), (.78, .56, .2), ORANGE, .08)
    B("Light", (0, 0, 3.66), (.58, .42, .26), YELLOW, .09, glow=True)
    B("LightCap", (0, 0, 3.82), (.36, .3, .08), CREAM, .03, shadow=False)
    # the crack: three thin pale strokes on the front of the glass
    for pos, dims, roll in (((.6, -.94, 2.98), (.04, .03, .3), 34), ((.72, -.93, 2.78), (.04, .03, .2), -12), ((.5, -.95, 2.82), (.04, .03, .18), 70), ((.78, -.92, 2.62), (.04, .03, .16), 30)):
        B("Crack", pos, dims, "FFFFFF", 0, deg(0, roll, 0), shadow=False)
    # the octopus: a round head, a paler top, eyes that glow, three short face tentacles
    B("Head", (0, -.16, 2.46), (1.34, 1.2, 1.08), PURPLE, .36)
    B("HeadTop", (0, -.1, 2.98), (.9, .8, .2), ACCENT, .09)
    for j, tag in ((-1, "R"), (1, "L")):
        B("Eye" + tag, (j * .32, -.765, 2.48), (.36, .08, .42), "1A1030", .05)
        B("EyeGlow", (j * .32, -.81, 2.48), (.2, .04, .24), YELLOW, 0, glow=True, shadow=False)
        B("EyeGlint", (j * .32 - .05, -.835, 2.55), (.07, .02, .07), "FFFFFF", 0, shadow=False)
        B("Spot", (j * .46, -.4, 2.92), (.16, .16, .08), ACCENT, .03, shadow=False)
        B("FaceArm", (j * .36, -.62, 1.96), (.26, .28, .34), DEEP, .08)
    B("FaceArm", (0, -.7, 1.92), (.26, .28, .3), PURPLE, .08)
    # side plates: blue with a yellow star on the alien's right, plain cream with a vent on its left
    B("SidePlate", (-1.26, -.1, 1.3), (.16, .78, .7), BLUE, .06)
    B("Star", (-1.36, -.1, 1.3), (.05, .16, .46), YELLOW, 0, shadow=False)
    B("Star", (-1.36, -.1, 1.34), (.05, .46, .16), YELLOW, 0, shadow=False)
    B("SidePlate", (1.26, -.1, 1.3), (.16, .78, .7), BLUE, .06)
    B("Star", (1.36, -.1, 1.3), (.05, .16, .46), YELLOW, 0, shadow=False)
    B("Star", (1.36, -.1, 1.34), (.05, .46, .16), YELLOW, 0, shadow=False)
    for j in (-1, 1):
        B("Shoulder", (j * .98, -.62, 1.74), (.5, .5, .3), ORANGE, .1, deg(0, 0, j * 40))
    # reactor backpack: a dark block, three cyan cells with cream caps and orange bands, two feed pipes
    B("Pack", (0, 1.28, 1.72), (1.5, .6, 1.16), DARK, .16)
    for z in (2.2, 1.24):
        B("PackStrap", (0, 1.46, z), (1.62, .36, .12), ORANGE, .04)
    B("PackTop", (0, 1.22, 2.36), (1.1, .44, .2), METAL, .08)
    for x in (-.46, 0, .46):
        B("Cell", (x, 1.62, 1.72), (.34, .3, .78), CYAN, .1, glow=True)
        B("CellCap", (x, 1.62, 2.16), (.4, .36, .14), CREAM, .05, shadow=False)
        B("CellBase", (x, 1.62, 1.28), (.4, .36, .14), CREAM, .05, shadow=False)
        B("CellBand", (x, 1.66, 1.72), (.38, .3, .12), ORANGE, .03, shadow=False)
    for j in (-1, 1):
        B("Pipe", (j * .82, 1.12, 2.06), (.16, .5, .16), METAL, .05, deg(24, 0, 0))
        B("PipeElbow", (j * .82, .82, 1.94), (.2, .2, .34), DARK, .06)
    # dish antenna on the left shoulder, behind the dome (the moving part)
    mast = deg(-14, 18, 0)
    B("Mast", (1.02, .86, 2.5), (.13, .13, 1.5), DARK, .03, mast, group="antenna")
    B("MastJoint", (.93, .78, 1.86), (.3, .3, .26), ORANGE, .08, group="antenna")
    dish = deg(-52, 26, 0)
    B("Dish", (1.3, .98, 3.4), (1.08, .66, .18), CREAM, .08, dish, group="antenna")
    B("DishCross", (1.3, .98, 3.4), (.66, 1.08, .18), CREAM, .08, dish, group="antenna")
    B("DishRim", (1.3, .98, 3.4), (.9, .9, .22), CREAM, .09, dish, group="antenna")
    B("DishInner", (1.31, .93, 3.46), (.62, .62, .12), CREAMD, .05, dish, group="antenna", shadow=False)
    B("DishPin", (1.34, .84, 3.56), (.1, .1, .36), METAL, .02, dish, group="antenna", shadow=False)
    B("DishTip", (1.37, .72, 3.7), (.16, .16, .16), CYAN, .04, dish, group="antenna", glow=True, shadow=False)
    s.pivot("antenna", (.93, .78, 1.86), '{ { kind = "sway", amp = 6, period = 2.8, phase = 0, axis = "z" } }')
    s.flourish = '''{
			every = 10, length = 2,
			moves = {
				{ part = "root", kind = "hop", amp = 0.25, axis = "y", at = 0, length = 0.5 },
				{ part = "antenna", kind = "swish", amp = 18, axis = "z", at = 0.3, length = 1.2 },
			},
		}'''
    s.lids = [("EyeR", PURPLE), ("EyeL", PURPLE)]
    return s
