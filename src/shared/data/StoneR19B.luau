--!strict
-- ReplicatedStorage.Shared.data.StoneR19B: the rock colours of Verdant under Flags.Round19B (owner, after playing Round 19A: "Replace
-- harsh yellow stone with more natural mossy stone"). Services/Meadow reads a ground kind's colours from here in place of data/WorldKit's
-- when the flag is on in World 1; a kind not listed keeps its kit colours, and with the flag off nothing here is read. Only colours:
-- tiles, materials and the spawn rule stay the kit's. Hex strings, as in the kit.
--   color = the top face, sideColor = the grass strip under the lip, bodyColor = the rock under it.
-- The three yellow kinds of Round 19A (mossStone D2C262, vineStone AFCE4E, rootStone E0B050) become weathered green-grey rock, each a
-- little different so a long wall still shows bands; the blue-violet cliffs (767B9A, 6A6F8E, A8AACC), which read royal blue at night,
-- lose their violet and take a faint moss cast.
local data: { [string]: { color: string?, sideColor: string?, bodyColor: string? } } = {
	mossStone = { sideColor = "5F8A3A", bodyColor = "8D9A7C" },
	vineStone = { sideColor = "557A34", bodyColor = "7F9070" },
	rootStone = { sideColor = "6E8A3A", bodyColor = "9A937C" },
	denRock = { color = "A3A68E", sideColor = "94977F", bodyColor = "878A74" },
	mossCliff = { bodyColor = "8B9488" },
	verdantCliff = { bodyColor = "858E84" },
	cliff = { bodyColor = "858E84" },
	outcrop = { bodyColor = "79827A" },
	paleStone = { bodyColor = "A9AE9F" },
}

return data
