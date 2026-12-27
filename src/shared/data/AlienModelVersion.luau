--!strict
-- data/AlienModelVersion: which geometry each Round 19 alien rebuild wears while Flags.Round19C is on (owner's provisional choice 2026-12-27:
-- the 19B look for all three; Moop keeps the 19C behaviour and movement either way). "19B" = ReplicatedStorage.DevModels19B, "19C" = DevModels19C
-- (tools/alien3d: species/<id>19b.py and species/<id>.py). Flip one string to switch a species; nothing else changes. Flag off: 19B always.
local AlienModelVersion = {
	Species = {
		Zapfinch = "19B",
		Mossbop = "19B",
		Otis = "19B",
	} :: { [string]: string },
}

return AlienModelVersion
