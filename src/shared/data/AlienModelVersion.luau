--!strict
-- data/AlienModelVersion: which geometry each Round 19 alien rebuild wears while Flags.Round19C is on. "19B" = ReplicatedStorage.DevModels19B,
-- "19C" = DevModels19C (tools/alien3d: species/<id>19b.py and species/<id>.py), "Original" = the model the species had before Round 19B
-- (its uploaded cube model, untouched). Flip one string to switch a species; nothing else changes. Flag off: 19B always.
-- Owner 2026-12-27: the 19B look for all three (Moop keeps the 19C behaviour and movement either way).
-- Owner 2026-12-28 (R-ASK-036): the Zapfinch redesign is rejected, so Zapfinch wears its original model; 19B and 19C stay selectable.
local AlienModelVersion = {
	Original = "Original",
	Species = {
		Zapfinch = "Original",
		Mossbop = "19B",
		Otis = "19B",
	} :: { [string]: string },
}

return AlienModelVersion
