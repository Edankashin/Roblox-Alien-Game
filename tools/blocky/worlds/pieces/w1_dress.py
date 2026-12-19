"""Verdant ground dressing (round 16): darker violet-brown stepped cliffs, lime lit grass, teal shade, a warmer terracotta path."""
RECIPES = {}

_CL = {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantRock", "material": "Grass", "spawn": True}
KINDS = {
    "grass": {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantDirt", "color": "86B82C", "sideColor": "8A8439", "bodyColor": "7A4A38", "material": "Grass", "spawn": True},
    "mossGrass": {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantDirt", "color": "1F7A52", "sideColor": "4E7A3A", "bodyColor": "6E4232", "material": "Grass", "spawn": True},
    "cloverGrass": {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantDirt", "color": "9ED02C", "sideColor": "B0B045", "bodyColor": "7A4A38", "material": "Grass", "spawn": True},
    "mossCliff": dict(_CL, color="7FB82C", sideColor="60507E", bodyColor="6A5686"),
    "verdantCliff": dict(_CL, color="6FA82C", sideColor="60507E", bodyColor="6A5686"),
    "cliff": dict(_CL, color="6FA82C", sideColor="60507E", bodyColor="6A5686"),
    "outcrop": {"top": "VerdantRock", "side": "VerdantRock", "body": "VerdantRock", "color": "7A68A8", "sideColor": "6A5686", "bodyColor": "54447E", "material": "Slate", "spawn": True},
    "path": {"top": "VerdantPath", "side": "VerdantDirt", "body": "VerdantDirt", "color": "D9915C", "sideColor": "8A4E36", "bodyColor": "7A4A38", "material": "Cobblestone", "spawn": True},
}
