--!strict
-- ReplicatedStorage.Shared.data.StoneR19B: the rock colours of Verdant under Flags.Round19B (owner, after playing Round 19A: "Replace
-- harsh yellow stone with more natural mossy stone"). Services/Meadow reads a ground kind's colours from here in place of data/WorldKit's
-- when the flag is on in World 1; a kind not listed keeps its kit look, and with the flag off nothing here is read. Materials and the
-- spawn rule stay the kit's. Hex strings, as in the kit.
--   color = the top face, sideColor = the grass strip under the lip, bodyColor = the rock under it.
-- The three yellow kinds of Round 19A (mossStone D2C262, vineStone AFCE4E, rootStone E0B050) become weathered green-grey rock, each a
-- little different so a long wall still shows bands; the blue-violet cliffs (767B9A, 6A6F8E, A8AACC), which read royal blue at night,
-- lose their violet and take a faint moss cast.
-- The rock picture is unchanged: VerdantRock already wears the grey strata tile "Rock" recoloured to the kind's bodyColor
-- (data/BlockTiles Borrow), so the colour below is the colour seen, before the light. Under the day's cool shade a green-grey went
-- teal on screen (first Studio look, 2026-12-27), so these lean warm: a lichen grey, never blue.
local data: { [string]: { color: string?, sideColor: string?, bodyColor: string?, top: string?, side: string?, body: string? } } = {
	mossStone = { sideColor = "5F8A3A", bodyColor = "979C7C" },
	vineStone = { sideColor = "557A34", bodyColor = "8A9472" },
	rootStone = { sideColor = "6E8A3A", bodyColor = "A39A80" },
	denRock = { color = "ACAA94", sideColor = "9C9A84", bodyColor = "8F8D78" },
	mossCliff = { bodyColor = "9A9A84" },
	verdantCliff = { bodyColor = "94957F" },
	cliff = { bodyColor = "94957F" },
	outcrop = { bodyColor = "838471" },
	paleStone = { bodyColor = "B4B3A0" },
}

return data
