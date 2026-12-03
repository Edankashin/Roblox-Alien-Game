--!strict
local Types = require(script.Parent.Parent.types.Types)

-- A world's own station skins (Neon Nexus: a vending table, a charging bench, a signal lamp), by world id then job: `variant` is the
-- strings suffix (STATION_<variant>, STATION_SHORT_<variant>, STATION_HINT_<variant>; Shared/StationNames) and `boxes` the block recipe
-- the camp renderer builds in place of the imported model (studs, feet at y = 0, centred on the station; boxes as data/WorldKit's).
-- The invisible station block keeps the collision and the nameplate. A world or job not listed keeps the usual name and model.
export type StationSkin = { variant: string, boxes: { Types.RecipeBox } }
local Skins: { [number]: { [string]: StationSkin } } = {
	[3] = {
		-- Vending Table (6 x 1.5 x 3): a dark slab with a cyan rim and a glowing menu screen
		Gather = { variant = "W3_Gather", boxes = {
			{ size = { 6, 1.5, 3 }, at = { 0, 0.75, 0 }, color = "2A2F5C", material = "Metal", collide = false },
			{ size = { 6.2, 0.2, 3.2 }, at = { 0, 1.5, 0 }, color = "00E5FF", material = "Neon", neon = true },
			{ size = { 4, 1.6, 0.2 }, at = { 0, 2.3, 1.4 }, color = "FFD86B", material = "Neon", neon = true },
			{ size = { 0.4, 1.6, 0.4 }, at = { -2.7, 2.3, 1.4 }, color = "3A3F78", material = "Metal" },
			{ size = { 0.4, 1.6, 0.4 }, at = { 2.7, 2.3, 1.4 }, color = "3A3F78", material = "Metal" },
		} },
		-- Charging Bench (5 x 2.5 x 3): a seat on two legs, a magenta strip and a row of cyan charge ports
		Build = { variant = "W3_Build", boxes = {
			{ size = { 5, 0.6, 3 }, at = { 0, 1.4, 0 }, color = "363B72", material = "Metal" },
			{ size = { 0.6, 1.1, 2.6 }, at = { -2.1, 0.55, 0 }, color = "2A2F5C", material = "Metal" },
			{ size = { 0.6, 1.1, 2.6 }, at = { 2.1, 0.55, 0 }, color = "2A2F5C", material = "Metal" },
			{ size = { 5, 1.4, 0.4 }, at = { 0, 2.1, -1.4 }, color = "2A2F5C", material = "Metal" },
			{ size = { 5.2, 0.2, 0.2 }, at = { 0, 1.75, 1.45 }, color = "FF2BD6", material = "Neon", neon = true },
			{ size = { 0.6, 0.2, 0.6 }, at = { -1.2, 1.75, 0 }, color = "00E5FF", material = "Neon", neon = true },
			{ size = { 0.6, 0.2, 0.6 }, at = { 0, 1.75, 0 }, color = "00E5FF", material = "Neon", neon = true },
			{ size = { 0.6, 0.2, 0.6 }, at = { 1.2, 1.75, 0 }, color = "00E5FF", material = "Neon", neon = true },
		} },
		-- Signal Lamp (2 x 4 x 2): a base, a pole and a yellow lamp head with a violet ring
		Spark = { variant = "W3_Spark", boxes = {
			{ size = { 2, 0.6, 2 }, at = { 0, 0.3, 0 }, color = "2A2F5C", material = "Metal" },
			{ size = { 0.5, 2.4, 0.5 }, at = { 0, 1.8, 0 }, color = "363B72", material = "Metal" },
			{ size = { 1.6, 1.2, 1.6 }, at = { 0, 3.4, 0 }, color = "FFE600", material = "Neon", neon = true },
			{ size = { 2, 0.2, 2 }, at = { 0, 2.9, 0 }, color = "8B5CF6", material = "Neon", neon = true },
		} },
	},
}

return Skins
