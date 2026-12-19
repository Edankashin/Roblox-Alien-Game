"""Verdant back-wall stone tones (round 18): a warm mauve-brown band stone and a pale lavender stone, laid between the slate tiers so the wall reads as banded rock, not one blue-grey (VerdantRock tile 131,130,197 x tint x ~0.76,0.81,1.04: C09478 gives about 95,72,94; A0A2C6 about 90,105,160 lighter)."""
RECIPES = {}

_CL = {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantRock", "material": "Grass", "spawn": True}
KINDS = {
    "bandStone": dict(_CL, color="6FA82C", sideColor="7A8A3A", bodyColor="C09478"),
    "paleStone": dict(_CL, color="7FB82C", sideColor="6E9238", bodyColor="A8AACC"),
}
