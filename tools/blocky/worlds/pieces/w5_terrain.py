"""Pearlreef terrain (round 17): darker teal seabed patches, so the floor is not one bright teal sheet."""
RECIPES = {}
_T = {"top": "ReefSand", "side": "ReefSand", "body": "ReefRock", "material": "Sand", "spawn": True}
KINDS = {
    "deepTeal": dict(_T, color="1F6C84", sideColor="1E5C80", bodyColor="2A5088"),
    "duskTeal": dict(_T, color="2A7E8E", sideColor="2A6C8C", bodyColor="2A5088"),
    "trenchDust": dict(_T, color="3C3C8C", sideColor="30307A", bodyColor="262058"),
}
