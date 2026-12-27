--!strict
-- ReplicatedStorage.Shared.data.GroundR19C: the Verdant ground palette of Round 19C (owner: "oversaturated grass", "unnatural terrain
-- transitions"; coordinator's look at player height: dirt cliff sides covered in orange, blue and purple specks, neon lime with a hard checker,
-- the teal biome with purple specks and bare cube steps). Services/Meadow layers this over data/StoneR19B when Flags.Round19C is on in World 1;
-- a kind not listed keeps its 19B look and with the flag off nothing here is read. Hex strings, as in the kit.
--   color = the top face, sideColor = the grass strip under the lip, bodyColor = the face under it; top/side/body = tile keys (data/BlockTiles).
-- Three patch tones of natural green (grass, meadowB, cloverGrass; lush and forest darker), muted so the two checker tones sit close together.
-- Every grass-family face under a lip is the grey strata rock tile in a warm earth grey ("VerdantRock", already used by the cliffs), never the
-- speckled dirt tile, so a one-stud step and a thirty-stud cliff read as stone and moss. The teal moonGrass lake ground is pulled to a green-teal
-- with the same rock body, so the biome edge is a change of tone and not of material.
local ROCK_EARTH = "8A8670"
local SIDE = "3C5A2C"

local data: { [string]: { color: string?, sideColor: string?, bodyColor: string?, top: string?, side: string?, body: string? } } = {
	grass = { color = "5E8638", sideColor = SIDE, bodyColor = ROCK_EARTH, body = "VerdantRock" },
	meadowB = { color = "56803A", sideColor = SIDE, bodyColor = ROCK_EARTH, body = "VerdantRock" },
	cloverGrass = { color = "668E3E", sideColor = "587A38", bodyColor = ROCK_EARTH, body = "VerdantRock" },
	lush = { color = "3E6A30", sideColor = "55703A", bodyColor = "7E7A66", body = "VerdantRock" },
	forest = { color = "446E34", sideColor = "55703A", bodyColor = "7E7A66", body = "VerdantRock" },
	mossGrass = { color = "3F7A54", sideColor = "55703A", bodyColor = "7E7A66", body = "VerdantRock" },
	cliff = { color = "3F6A30", sideColor = SIDE },
	verdantCliff = { color = "3F6A30", sideColor = SIDE },
	mossCliff = { color = "47733A", sideColor = SIDE },
	outcrop = { color = "3C6634", sideColor = SIDE },
	paleStone = { color = "4A7636", sideColor = SIDE },
	mossStone = { color = "46703A", sideColor = SIDE },
	vineStone = { color = "3E6A34", sideColor = SIDE },
	rootStone = { color = "487438", sideColor = SIDE },
	path = { color = "B8946A", sideColor = "7E7662", bodyColor = ROCK_EARTH, side = "VerdantRock", body = "VerdantRock" },
	dirt = { color = "8A7358", sideColor = "7E7662", bodyColor = "7E7662", top = "VerdantDirt", side = "VerdantRock", body = "VerdantRock" },
	earth = { color = "8E7658", sideColor = "7E7662", bodyColor = "7E7662", side = "VerdantRock", body = "VerdantRock" },
	moonGrass = { color = "4F8A60", sideColor = "56784A", bodyColor = "7A7A64", top = "VerdantGrass", side = "VerdantGrassSide", body = "VerdantRock" },
}

return data
