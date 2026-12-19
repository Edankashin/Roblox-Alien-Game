"""Verdant ground dressing (round 16; cliffs fixed in round 17): board-grey lavender stone (the VerdantRock tile is periwinkle 131,130,197, so in Studio at 15:00 a tint of 767B9A gives about the board's slate lavender 90,100,160 (screen ~ 0.76, 0.81, 1.04 x tint)), moss-green sides and moss on every ledge, lime lit grass, teal shade, a warmer terracotta path."""
RECIPES = {}

_CL = {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantRock", "material": "Grass", "spawn": True}
KINDS = {
    "grass": {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantDirt", "color": "86B82C", "sideColor": "8A8439", "bodyColor": "7A4A38", "material": "Grass", "spawn": True},
    "mossGrass": {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantDirt", "color": "1F7A52", "sideColor": "4E7A3A", "bodyColor": "6E4232", "material": "Grass", "spawn": True},
    "cloverGrass": {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantDirt", "color": "9ED02C", "sideColor": "B0B045", "bodyColor": "7A4A38", "material": "Grass", "spawn": True},
    "mossCliff": dict(_CL, color="7FB82C", sideColor="6E9238", bodyColor="767B9A"),
    "verdantCliff": dict(_CL, color="6FA82C", sideColor="6E9238", bodyColor="767B9A"),
    "cliff": dict(_CL, color="6FA82C", sideColor="6E9238", bodyColor="767B9A"),
    "outcrop": dict(_CL, color="5E9A34", sideColor="6E9238", bodyColor="6A6F8E"),
    "path": {"top": "VerdantPath", "side": "VerdantDirt", "body": "VerdantDirt", "color": "D9915C", "sideColor": "8A4E36", "bodyColor": "7A4A38", "material": "Cobblestone", "spawn": True},
}
