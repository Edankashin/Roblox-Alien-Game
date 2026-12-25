--!strict
-- ReplicatedStorage.Shared.data.ExpeditionStations (Round 18): the look of the World 1 stations in the expedition camp (data/Camp holds the
-- positions and slot rows; data/StationSkins holds the other worlds' skins).
-- Round 18 (Flags.Round18): the World 1 camp's expedition stations, each a workplace that explains itself, with a spot in front (+Z, or +X for
-- the generator) where the crew alien stands. Studs, feet at y = 0, centred on the station; `shape` Block, Cylinder (`axis` "Y" stands it up)
-- or Ball. `on` is what the piece does once a crew alien works there: a new colour or material, a `transparency`, a `shift` (studs), a `rot`
-- (degrees about `hinge`, a point in the piece's own frame: a lid opening). `loop` repeats while it works: kind "slide" (move by `delta`,
-- then start over: a belt) or "blink" (transparency to `transparency` and back). `light` is a PointLight that is on only while it works.
-- PlateLift raises the nameplate above the taller look. Positions and slot rows stay as data/Camp has them.
export type ExpeditionOn = { color: string?, material: string?, transparency: number?, shift: { number }?, rot: { number }?, hinge: { number }? }
export type ExpeditionLoop = { kind: string, seconds: number, delta: { number }?, transparency: number? }
export type ExpeditionLight = { color: string, range: number, brightness: number }
export type ExpeditionPiece = {
	name: string,
	shape: string,
	size: { number },
	at: { number },
	rot: { number }?,
	axis: string?,
	color: string,
	material: string,
	transparency: number?,
	on: ExpeditionOn?,
	loop: ExpeditionLoop?,
	light: ExpeditionLight?,
}
export type ExpeditionStation = { PlateLift: number, TopLift: number, pieces: { ExpeditionPiece } }

local Expedition: { [number]: { [string]: ExpeditionStation } } = {
	[1] = {
		-- Supply Table (6 x 1.5 x 3): a table with an open crate of sorted scrap, a closed crate whose lid lifts, a sorting belt and a lamp
		Gather = { PlateLift = 1.7, TopLift = 3.2, pieces = {
			{ name = "Top", shape = "Block", size = { 6, 0.3, 3 }, at = { 0, 1.25, 0 }, color = "A9794B", material = "WoodPlanks" },
			{ name = "LegA", shape = "Block", size = { 0.4, 1.1, 0.4 }, at = { -2.7, 0.55, -1.2 }, color = "7A5230", material = "WoodPlanks" },
			{ name = "LegB", shape = "Block", size = { 0.4, 1.1, 0.4 }, at = { 2.7, 0.55, -1.2 }, color = "7A5230", material = "WoodPlanks" },
			{ name = "LegC", shape = "Block", size = { 0.4, 1.1, 0.4 }, at = { -2.7, 0.55, 1.2 }, color = "7A5230", material = "WoodPlanks" },
			{ name = "LegD", shape = "Block", size = { 0.4, 1.1, 0.4 }, at = { 2.7, 0.55, 1.2 }, color = "7A5230", material = "WoodPlanks" },
			{ name = "OpenCrateBase", shape = "Block", size = { 1.5, 0.15, 1.3 }, at = { -1.9, 1.48, 0 }, color = "8C95A3", material = "Metal" },
			{ name = "OpenCrateW1", shape = "Block", size = { 1.5, 0.6, 0.12 }, at = { -1.9, 1.8, -0.62 }, color = "8C95A3", material = "Metal" },
			{ name = "OpenCrateW2", shape = "Block", size = { 1.5, 0.6, 0.12 }, at = { -1.9, 1.8, 0.62 }, color = "8C95A3", material = "Metal" },
			{ name = "OpenCrateW3", shape = "Block", size = { 0.12, 0.6, 1.3 }, at = { -2.6, 1.8, 0 }, color = "8C95A3", material = "Metal" },
			{ name = "OpenCrateW4", shape = "Block", size = { 0.12, 0.6, 1.3 }, at = { -1.2, 1.8, 0 }, color = "8C95A3", material = "Metal" },
			{ name = "CrateBitA", shape = "Block", size = { 0.45, 0.4, 0.45 }, at = { -2.2, 1.7, -0.2 }, color = "FFC83D", material = "Metal", rot = { 0, 20, 0 } },
			{ name = "CrateBitB", shape = "Block", size = { 0.4, 0.35, 0.4 }, at = { -1.6, 1.68, 0.2 }, color = "F28A2E", material = "Metal", rot = { 0, -30, 0 } },
			{ name = "CrateBitC", shape = "Block", size = { 0.35, 0.5, 0.35 }, at = { -1.9, 1.78, 0.35 }, color = "FFE08A", material = "Metal", rot = { 0, 50, 0 } },
			{ name = "CrateBody", shape = "Block", size = { 1.5, 0.8, 1.3 }, at = { 0.1, 1.8, 0 }, color = "5B6472", material = "Metal" },
			{ name = "CrateBand", shape = "Block", size = { 1.52, 0.18, 1.32 }, at = { 0.1, 1.8, 0 }, color = "FFC83D", material = "SmoothPlastic" },
			{ name = "CrateLid", shape = "Block", size = { 1.6, 0.15, 1.4 }, at = { 0.1, 2.28, 0 }, color = "6B7480", material = "Metal", on = { rot = { -105, 0, 0 }, hinge = { 0, 0, -0.7 } } },
			{ name = "TrayBase", shape = "Block", size = { 1.9, 0.12, 2.4 }, at = { 2.1, 1.46, 0 }, color = "3A3F4A", material = "Metal" },
			{ name = "TrayRimA", shape = "Block", size = { 0.1, 0.22, 2.4 }, at = { 1.2, 1.58, 0 }, color = "8C95A3", material = "Metal" },
			{ name = "TrayRimB", shape = "Block", size = { 0.1, 0.22, 2.4 }, at = { 3.0, 1.58, 0 }, color = "8C95A3", material = "Metal" },
			{ name = "BeltBit1", shape = "Block", size = { 0.36, 0.26, 0.36 }, at = { 2.1, 1.65, -1.0 }, color = "FFC83D", material = "Metal", loop = { kind = "slide", seconds = 1.6, delta = { 0, 0, 0.8 } } },
			{ name = "BeltBit2", shape = "Block", size = { 0.36, 0.26, 0.36 }, at = { 2.1, 1.65, -0.6 }, color = "F28A2E", material = "Metal", loop = { kind = "slide", seconds = 1.6, delta = { 0, 0, 0.8 } } },
			{ name = "BeltBit3", shape = "Block", size = { 0.36, 0.26, 0.36 }, at = { 2.1, 1.65, -0.2 }, color = "FFC83D", material = "Metal", loop = { kind = "slide", seconds = 1.6, delta = { 0, 0, 0.8 } } },
			{ name = "BeltBit4", shape = "Block", size = { 0.36, 0.26, 0.36 }, at = { 2.1, 1.65, 0.2 }, color = "F28A2E", material = "Metal", loop = { kind = "slide", seconds = 1.6, delta = { 0, 0, 0.8 } } },
			{ name = "BeltBit5", shape = "Block", size = { 0.36, 0.26, 0.36 }, at = { 2.1, 1.65, 0.6 }, color = "FFC83D", material = "Metal", loop = { kind = "slide", seconds = 1.6, delta = { 0, 0, 0.8 } } },
			{ name = "BeltBit6", shape = "Block", size = { 0.36, 0.26, 0.36 }, at = { 2.1, 1.65, 1.0 }, color = "F28A2E", material = "Metal", loop = { kind = "slide", seconds = 1.6, delta = { 0, 0, 0.8 } } },
			{ name = "LampPole", shape = "Block", size = { 0.15, 1.4, 0.15 }, at = { -2.7, 2.1, -1.1 }, color = "4B5563", material = "Metal" },
			{ name = "LampHead", shape = "Block", size = { 0.6, 0.45, 0.6 }, at = { -2.7, 2.95, -1.1 }, color = "6B6A55", material = "SmoothPlastic", on = { color = "FFD86B", material = "Neon" }, light = { color = "FFD86B", range = 14, brightness = 1.6 } },
		} },
		-- Repair Bench (5 x 2.5 x 3): a workbench with a vice, a hull plate on trestles, a tool rack and a work lamp
		Build = { PlateLift = 1.8, TopLift = 3.6, pieces = {
			{ name = "Top", shape = "Block", size = { 5, 0.4, 3 }, at = { 0, 1.3, 0 }, color = "6B4A2E", material = "WoodPlanks" },
			{ name = "LegA", shape = "Block", size = { 0.4, 1.1, 0.4 }, at = { -2.1, 0.55, -1.2 }, color = "4A331F", material = "WoodPlanks" },
			{ name = "LegB", shape = "Block", size = { 0.4, 1.1, 0.4 }, at = { 2.1, 0.55, -1.2 }, color = "4A331F", material = "WoodPlanks" },
			{ name = "LegC", shape = "Block", size = { 0.4, 1.1, 0.4 }, at = { -2.1, 0.55, 1.2 }, color = "4A331F", material = "WoodPlanks" },
			{ name = "LegD", shape = "Block", size = { 0.4, 1.1, 0.4 }, at = { 2.1, 0.55, 1.2 }, color = "4A331F", material = "WoodPlanks" },
			{ name = "Rack", shape = "Block", size = { 4.6, 1.8, 0.2 }, at = { 0, 2.4, -1.4 }, color = "5A3E26", material = "WoodPlanks" },
			{ name = "HammerHandle", shape = "Block", size = { 0.15, 0.9, 0.15 }, at = { -1.6, 2.4, -1.22 }, color = "A9794B", material = "WoodPlanks" },
			{ name = "HammerHead", shape = "Block", size = { 0.55, 0.28, 0.28 }, at = { -1.6, 2.9, -1.22 }, color = "6B7480", material = "Metal" },
			{ name = "Wrench", shape = "Block", size = { 0.14, 1.2, 0.12 }, at = { -0.6, 2.4, -1.22 }, color = "9AA3AF", material = "Metal" },
			{ name = "WrenchHead", shape = "Block", size = { 0.45, 0.3, 0.12 }, at = { -0.6, 3.0, -1.22 }, color = "9AA3AF", material = "Metal" },
			{ name = "Saw", shape = "Block", size = { 1.0, 0.4, 0.08 }, at = { 0.8, 2.5, -1.24 }, color = "B6BEC9", material = "Metal" },
			{ name = "SawHandle", shape = "Block", size = { 0.3, 0.3, 0.1 }, at = { 1.45, 2.5, -1.24 }, color = "F28A2E", material = "SmoothPlastic" },
			{ name = "PegA", shape = "Block", size = { 0.12, 0.12, 0.2 }, at = { -1.6, 3.2, -1.2 }, color = "3A3F4A", material = "Metal" },
			{ name = "PegB", shape = "Block", size = { 0.12, 0.12, 0.2 }, at = { -0.6, 3.3, -1.2 }, color = "3A3F4A", material = "Metal" },
			{ name = "TrestleA", shape = "Block", size = { 0.35, 0.5, 1.3 }, at = { -1.5, 1.75, 0.2 }, color = "4B5563", material = "Metal" },
			{ name = "TrestleB", shape = "Block", size = { 0.35, 0.5, 1.3 }, at = { 0.5, 1.75, 0.2 }, color = "4B5563", material = "Metal" },
			{ name = "HullPlate", shape = "Block", size = { 2.8, 0.18, 1.6 }, at = { -0.5, 2.09, 0.2 }, color = "EDE6D3", material = "SmoothPlastic", on = { color = "FFF4DC" } },
			{ name = "PlateStripe", shape = "Block", size = { 1.8, 0.04, 0.5 }, at = { -0.5, 2.2, 0.2 }, color = "4FA85A", material = "SmoothPlastic" },
			{ name = "PlateSpark", shape = "Ball", size = { 0.3, 0.3, 0.3 }, at = { 0.4, 2.25, 0.2 }, color = "FFE9A8", material = "Neon", transparency = 1, on = { transparency = 0.15 }, loop = { kind = "blink", seconds = 0.18, transparency = 0.9 }, light = { color = "FFD86B", range = 8, brightness = 1.2 } },
			{ name = "ViceBody", shape = "Block", size = { 0.9, 0.6, 0.9 }, at = { 1.9, 1.8, 0.9 }, color = "4B5563", material = "Metal" },
			{ name = "ViceJaw", shape = "Block", size = { 0.2, 0.55, 0.8 }, at = { 1.35, 1.85, 0.9 }, color = "8C95A3", material = "Metal", on = { shift = { 0.18, 0, 0 } } },
			{ name = "ViceRod", shape = "Block", size = { 0.12, 0.12, 0.7 }, at = { 1.9, 1.85, 1.5 }, color = "9AA3AF", material = "Metal" },
			{ name = "LampPole", shape = "Block", size = { 0.15, 1.2, 0.15 }, at = { -2.2, 2.1, 1.0 }, color = "4B5563", material = "Metal" },
			{ name = "LampHead", shape = "Block", size = { 0.6, 0.4, 0.6 }, at = { -2.2, 2.85, 1.0 }, color = "6B6A55", material = "SmoothPlastic", on = { color = "FFD86B", material = "Neon" }, light = { color = "FFD86B", range = 14, brightness = 1.6 } },
		} },
		-- Generator (2 x 4 x 2): a small generator with a copper coil, a status lamp and a cable run pointing at the ship (-Z)
		Spark = { PlateLift = 1.3, TopLift = 3.8, pieces = {
			{ name = "Base", shape = "Block", size = { 2.6, 0.5, 2.4 }, at = { 0, 0.25, 0 }, color = "2F3440", material = "Metal" },
			{ name = "Body", shape = "Block", size = { 2.0, 1.3, 1.8 }, at = { 0, 1.15, 0 }, color = "F2B632", material = "Metal" },
			{ name = "BodyBand", shape = "Block", size = { 2.04, 0.25, 1.84 }, at = { 0, 0.95, 0 }, color = "2F3440", material = "Metal" },
			{ name = "Exhaust", shape = "Cylinder", axis = "Y", size = { 0.9, 0.3, 0.3 }, at = { -0.7, 2.25, -0.4 }, color = "6B7480", material = "Metal" },
			{ name = "CoilPost", shape = "Cylinder", axis = "Y", size = { 1.5, 0.35, 0.35 }, at = { 0.1, 2.45, 0 }, color = "9AA3AF", material = "Metal" },
			{ name = "CoilA", shape = "Cylinder", axis = "Y", size = { 0.3, 1.2, 1.2 }, at = { 0.1, 2.0, 0 }, color = "C8743A", material = "Metal", on = { color = "FFA94D", material = "Neon" } },
			{ name = "CoilB", shape = "Cylinder", axis = "Y", size = { 0.3, 1.2, 1.2 }, at = { 0.1, 2.4, 0 }, color = "C8743A", material = "Metal", on = { color = "FFA94D", material = "Neon" } },
			{ name = "CoilC", shape = "Cylinder", axis = "Y", size = { 0.3, 1.2, 1.2 }, at = { 0.1, 2.8, 0 }, color = "C8743A", material = "Metal", on = { color = "FFA94D", material = "Neon" } },
			{ name = "CoilTop", shape = "Ball", size = { 0.6, 0.6, 0.6 }, at = { 0.1, 3.45, 0 }, color = "4B5563", material = "Metal", on = { color = "9BE8FF", material = "Neon" }, loop = { kind = "blink", seconds = 0.35, transparency = 0.5 }, light = { color = "7FE7FF", range = 16, brightness = 1.8 } },
			{ name = "StatusLamp", shape = "Block", size = { 0.3, 0.3, 0.3 }, at = { 1.05, 1.55, 0.5 }, color = "7A2A2A", material = "SmoothPlastic", on = { color = "4DFF88", material = "Neon" } },
			{ name = "Panel", shape = "Block", size = { 0.1, 0.7, 1.2 }, at = { 1.03, 1.0, -0.2 }, color = "23252E", material = "Metal" },
			{ name = "KnobA", shape = "Cylinder", size = { 0.18, 0.3, 0.3 }, at = { 1.12, 1.1, -0.5 }, color = "C7BC9E", material = "SmoothPlastic" },
			{ name = "KnobB", shape = "Cylinder", size = { 0.18, 0.3, 0.3 }, at = { 1.12, 1.1, 0.1 }, color = "C7BC9E", material = "SmoothPlastic" },
			{ name = "Cable", shape = "Block", size = { 0.3, 0.22, 13 }, at = { 0, 0.15, -7.5 }, color = "23252E", material = "SmoothPlastic" },
			{ name = "CableGlow", shape = "Block", size = { 0.1, 0.05, 13 }, at = { 0, 0.28, -7.5 }, color = "7FE7FF", material = "Neon", transparency = 1, on = { transparency = 0.35 } },
			{ name = "ClampA", shape = "Block", size = { 0.7, 0.3, 0.5 }, at = { 0, 0.2, -4 }, color = "6B7480", material = "Metal" },
			{ name = "ClampB", shape = "Block", size = { 0.7, 0.3, 0.5 }, at = { 0, 0.2, -8 }, color = "6B7480", material = "Metal" },
			{ name = "ClampC", shape = "Block", size = { 0.7, 0.3, 0.5 }, at = { 0, 0.2, -12 }, color = "6B7480", material = "Metal" },
			{ name = "Plug", shape = "Block", size = { 0.7, 0.5, 0.7 }, at = { 0, 0.3, -14.2 }, color = "3A3F4A", material = "Metal" },
		} },
	},
}

return Expedition
