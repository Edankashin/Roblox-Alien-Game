--!strict
-- The hover train of the raised ring (decision B69; Neon Nexus). Every number the train, its schedule and its look use. The ring's path,
-- height and four stops are not here: they come from the generated world (data/WorldGen<id> Ring, written by tools/blocky/world_gen.py
-- from the description's `ring` key), so the track and the train can never disagree. Stop names are strings HOVER_STOP_<stop id>.
-- Shared/HoverTrainMath turns these numbers and the ring into where the train is at a given server time; Services/HoverTrain publishes
-- the start time; World/HoverTrainRenderer draws and moves it on each client.

local HoverTrain = {
	-- schedule
	SpeedStudsPerSecond = 24, -- cruising speed along the track (it stops dead at a stop and leaves at once: the platform is short)
	DwellSeconds = 10, -- the train waits this long at each stop, the time to step aboard or off
	CornerBlendStuds = 6, -- the cars turn their heading smoothly over this many studs either side of a corner of the ring
	-- the train: its cars in a line, the train's middle at the stop while it dwells
	CarCount = 2,
	CarLengthStuds = 9, -- along the track
	CarWidthStuds = 5, -- across it; the rail is 2.5 wide, the deck overhangs the stop platform's edge and floats above it
	CarGapStuds = 0.5,
	DeckThicknessStuds = 0.4, -- the walkable slab, the one collidable part of a car
	DeckLiftStuds = 0.2, -- the deck's underside floats this far over the rail's top (data/WorldKit HoverRail is 0.5 studs thick)
	RailThicknessStuds = 0.5,
	CanopyHeightStuds = 3.4, -- the roof slab over the deck, never collidable
	-- a car's look, in the kit's neon style
	BodyColor = "2A2F5C",
	DeckColor = "1B1F3B",
	StripColor = "00E5FF", -- the neon strip along each side
	NoseColor = "FF2BD6", -- the lamp at each end
	WindowColors = { "FFD86B", "00E5FF" }, -- lit windows along the canopy
	WindowsPerSide = 6,
	WindowLitFraction = 0.6, -- the share of window cells lit, seeded by car and side so every client draws the same pattern
	WindowSeed = 20261203,
	-- boarding and sound
	BoardingRadiusStuds = 14, -- the arrival chime plays for a player within this distance of the stop the train has just reached
	HumRangeStuds = { min = 8, max = 70 }, -- 3D roll-off of the hum that follows the first car
	ChimeRangeStuds = { min = 14, max = 90 },
	ChimeSeconds = 4, -- longest a chime may play
	-- the stop labels: a small outlined world label above each stop (Scale only; a Billboard's size is in studs)
	LabelLiftStuds = 7, -- over the stop's platform
	LabelSizeStuds = { w = 8, h = 1.6 },
	LabelMaxDistanceStuds = 120,
}

return HoverTrain
